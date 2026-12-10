<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreReportRequest;
use App\Http\Resources\ReportResource;
use App\Models\Report;
use App\Models\ReportAttachment;
use App\Models\ReportStatusHistory;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class ReportController extends Controller
{
    /**
     * Daftar laporan milik pengguna login (S-04).
     */
    public function index(Request $request): JsonResponse
    {
        $userId = $request->user()->id;

        $query = Report::where('reporter_id', $userId)
            ->with(['category', 'attachments']);

        // Filter opsional berdasarkan status
        if ($request->has('status')) {
            $allowed = ['menunggu_verifikasi', 'diproses', 'selesai', 'ditolak'];

            if (!in_array($request->status, $allowed, true)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Filter status tidak valid.',
                ], 422);
            }

            $query->where('status', $request->status);
        }

        $reports = $query->orderByDesc('created_at')->paginate(20);

        return response()->json([
            'success' => true,
            'message' => 'Daftar laporan berhasil diambil.',
            'data'    => ReportResource::collection($reports),
            'meta'    => [
                'current_page' => $reports->currentPage(),
                'last_page'    => $reports->lastPage(),
                'per_page'     => $reports->perPage(),
                'total'        => $reports->total(),
            ],
        ]);
    }

    /** Daftar seluruh laporan untuk admin. */
    public function adminIndex(Request $request): JsonResponse
    {
        if ($request->user()->profile?->role !== 'admin') {
            return response()->json([
                'success' => false,
                'message' => 'Akses khusus admin.',
            ], 403);
        }

        $query = Report::with(['category', 'attachments']);
        $allowed = ['menunggu_verifikasi', 'diproses', 'selesai', 'ditolak'];
        if ($request->filled('status')) {
            if (!in_array($request->status, $allowed, true)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Filter status tidak valid.',
                ], 422);
            }
            $query->where('status', $request->status);
        }

        $reports = $query->orderByDesc('created_at')->paginate(20);

        return response()->json([
            'success' => true,
            'message' => 'Daftar semua laporan berhasil diambil.',
            'data' => ReportResource::collection($reports),
            'meta' => [
                'current_page' => $reports->currentPage(),
                'last_page' => $reports->lastPage(),
                'per_page' => $reports->perPage(),
                'total' => $reports->total(),
            ],
        ]);
    }

    /** Detail laporan mana pun untuk admin. */
    public function adminShow(Request $request, string $report): JsonResponse
    {
        if ($request->user()->profile?->role !== 'admin') {
            return response()->json([
                'success' => false,
                'message' => 'Akses khusus admin.',
            ], 403);
        }

        $reportModel = Report::where('id', $report)
            ->with(['category', 'attachments', 'statusHistory.changer', 'reporter.user'])
            ->first();

        if (!$reportModel) {
            return response()->json([
                'success' => false,
                'message' => 'Laporan tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail laporan berhasil diambil.',
            'data' => ReportResource::detail($reportModel),
        ]);
    }

    /** Ubah status laporan dan catat perubahan pada riwayat yang sudah ada. */
    public function adminUpdateStatus(Request $request, string $report): JsonResponse
    {
        if ($request->user()->profile?->role !== 'admin') {
            return response()->json([
                'success' => false,
                'message' => 'Akses khusus admin.',
            ], 403);
        }

        $validated = $request->validate([
            'status' => ['required', 'in:diproses,ditolak'],
            'note' => ['required_if:status,ditolak', 'nullable', 'string', 'max:2000'],
        ]);

        $reportModel = Report::find($report);
        if (!$reportModel) {
            return response()->json([
                'success' => false,
                'message' => 'Laporan tidak ditemukan.',
            ], 404);
        }

        $newStatus = $validated['status'];
        $transitions = ['menunggu_verifikasi' => ['diproses', 'ditolak']];
        if (!in_array($newStatus, $transitions[$reportModel->status] ?? [], true)) {
            return response()->json([
                'success' => false,
                'message' => 'Perubahan status laporan tidak valid.',
            ], 422);
        }

        DB::transaction(function () use ($request, $reportModel, $newStatus, $validated) {
            $oldStatus = $reportModel->status;
            $reportModel->update(['status' => $newStatus]);

            $defaultNotes = [
                'diproses' => 'Laporan diterima dan mulai dikerjakan oleh admin.',
            ];
            ReportStatusHistory::create([
                'report_id' => $reportModel->id,
                'changed_by' => $request->user()->id,
                'old_status' => $oldStatus,
                'new_status' => $newStatus,
                'note' => $validated['note'] ?? $defaultNotes[$newStatus] ?? null,
            ]);
        });

        $reportModel->load(['category', 'attachments', 'statusHistory.changer']);

        return response()->json([
            'success' => true,
            'message' => 'Status laporan berhasil diperbarui.',
            'data' => ReportResource::detail($reportModel),
        ]);
    }

    /** Simpan bukti dan catatan penanganan, lalu tandai laporan selesai. */
    public function adminComplete(Request $request, string $report): JsonResponse
    {
        if ($request->user()->profile?->role !== 'admin') {
            return response()->json([
                'success' => false,
                'message' => 'Akses khusus admin.',
            ], 403);
        }

        $validated = $request->validate([
            'note' => ['required', 'string', 'min:3', 'max:2000'],
            'photos' => ['required', 'array', 'min:1', 'max:3'],
            'photos.*' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120'],
        ]);

        $reportModel = Report::find($report);
        if (!$reportModel) {
            return response()->json([
                'success' => false,
                'message' => 'Laporan tidak ditemukan.',
            ], 404);
        }
        if ($reportModel->status !== 'diproses') {
            return response()->json([
                'success' => false,
                'message' => 'Hanya laporan yang sedang dikerjakan dapat diselesaikan.',
            ], 422);
        }
        if ($reportModel->attachments()->where('attachment_type', 'bukti_penanganan')->count() + count($request->file('photos', [])) > 3) {
            return response()->json([
                'success' => false,
                'message' => 'Bukti penanganan maksimal 3 foto.',
            ], 422);
        }

        $savedFiles = [];
        try {
            DB::transaction(function () use ($request, $reportModel, $validated, &$savedFiles) {
                foreach ($request->file('photos') as $photo) {
                    $filename = Str::uuid().'.'.$photo->getClientOriginalExtension();
                    $path = Storage::disk('public')->putFileAs(
                        'reports/'.$reportModel->id.'/completion',
                        $photo,
                        $filename,
                    );
                    $savedFiles[] = $path;

                    ReportAttachment::create([
                        'report_id' => $reportModel->id,
                        'uploaded_by' => $request->user()->id,
                        'file_url' => $path,
                        'attachment_type' => 'bukti_penanganan',
                    ]);
                }

                $oldStatus = $reportModel->status;
                $reportModel->update(['status' => 'selesai']);
                ReportStatusHistory::create([
                    'report_id' => $reportModel->id,
                    'changed_by' => $request->user()->id,
                    'old_status' => $oldStatus,
                    'new_status' => 'selesai',
                    'note' => $validated['note'],
                ]);
            });
        } catch (\Throwable $error) {
            foreach ($savedFiles as $path) {
                Storage::disk('public')->delete($path);
            }
            throw $error;
        }

        $reportModel->load([
            'category', 'attachments', 'statusHistory.changer', 'reporter.user',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Laporan ditandai selesai.',
            'data' => ReportResource::detail($reportModel),
        ]);
    }

    /**
     * Detail laporan milik pengguna login (S-07).
     */
    public function show(Request $request, string $report): JsonResponse
    {
        $userId = $request->user()->id;

        $reportModel = Report::where('id', $report)
            ->where('reporter_id', $userId)
            ->with(['category', 'attachments', 'statusHistory.changer'])
            ->first();

        if (!$reportModel) {
            return response()->json([
                'success' => false,
                'message' => 'Laporan tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail laporan berhasil diambil.',
            'data'    => ReportResource::detail($reportModel),
        ]);
    }

    /**
     * Kirim laporan baru (S-05).
     */
    public function store(StoreReportRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $userId = $request->user()->id;

        $savedFiles = [];

        try {
            $report = DB::transaction(function () use ($validated, $userId, $request, &$savedFiles) {

                // 1. Buat laporan
                $report = Report::create([
                    'reporter_id' => $userId,
                    'category_id' => $validated['category_id'],
                    'description' => $validated['description'],
                    'latitude'    => $validated['latitude'],
                    'longitude'   => $validated['longitude'],
                    'address'     => $validated['address'] ?? null,
                    'status'      => 'menunggu_verifikasi',
                ]);

                // 2. Simpan foto
                foreach ($request->file('photos') as $photo) {
                    $extension = $photo->getClientOriginalExtension();
                    $filename  = Str::uuid() . '.' . $extension;
                    $folder    = 'reports/' . $report->id;

                    $path = Storage::disk('public')->putFileAs($folder, $photo, $filename);
                    $savedFiles[] = $path;

                    ReportAttachment::create([
                        'report_id'       => $report->id,
                        'uploaded_by'     => $userId,
                        'file_url'        => $path,
                        'attachment_type' => 'foto_laporan',
                    ]);
                }

                // 3. Riwayat status awal
                ReportStatusHistory::create([
                    'report_id'  => $report->id,
                    'changed_by' => $userId,
                    'old_status' => null,
                    'new_status' => 'menunggu_verifikasi',
                    'note'       => 'Laporan dikirim oleh warga.',
                ]);

                return $report;
            });
        } catch (\Throwable $e) {
            // Cleanup file yang sudah tersimpan
            foreach ($savedFiles as $path) {
                Storage::disk('public')->delete($path);
            }
            throw $e;
        }

        // Muat relasi untuk response detail
        $report->load(['category', 'attachments', 'statusHistory.changer']);

        return response()->json([
            'success' => true,
            'message' => 'Laporan berhasil dikirim.',
            'data'    => ReportResource::detail($report),
        ], 201);
    }
}
