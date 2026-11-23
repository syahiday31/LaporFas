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
