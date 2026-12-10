<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ReportResource extends JsonResource
{
    /**
     * Pemetaan status ke label tampilan.
     */
    private const STATUS_LABELS = [
        'menunggu_verifikasi' => 'Menunggu Verifikasi',
        'diproses'            => 'Sedang Dikerjakan',
        'selesai'             => 'Selesai',
        'ditolak'             => 'Ditolak',
    ];

    /**
     * Flag detail — diset lewat konstruktor statis.
     */
    protected bool $isDetail = false;

    /**
     * Buat resource dengan mode detail.
     */
    public static function detail($resource): self
    {
        $instance = new self($resource);
        $instance->isDetail = true;
        return $instance;
    }

    /**
     * Transform the resource into an array.
     */
    public function toArray(Request $request): array
    {
        $fotoLaporan = $this->attachments
            ->where('attachment_type', 'foto_laporan')
            ->sortBy('created_at')
            ->values();

        $data = [
            'id'            => $this->id,
            'description'   => $this->description,
            'address'       => $this->address,
            'latitude'      => (float) $this->latitude,
            'longitude'     => (float) $this->longitude,
            'status'        => $this->status,
            'status_label'  => self::STATUS_LABELS[$this->status] ?? $this->status,
            'created_at'    => $this->created_at->toIso8601String(),
            'updated_at'    => $this->updated_at->toIso8601String(),
            'category'      => [
                'id'   => $this->category->id,
                'name' => $this->category->name,
            ],
            'photos_count'  => $fotoLaporan->count(),
            'thumbnail_url' => $fotoLaporan->first()?->url,
        ];

        if ($this->isDetail) {
            $data['reporter'] = [
                'full_name' => $this->reporter?->full_name,
                'phone' => $this->reporter?->phone,
                'email' => $this->reporter?->user?->email,
            ];

            $buktiPenanganan = $this->attachments
                ->where('attachment_type', 'bukti_penanganan')
                ->sortBy('created_at')
                ->values();

            $data['photos'] = $fotoLaporan->map(fn ($a) => [
                'id'      => $a->id,
                'url'     => $a->url,
                'caption' => $a->caption,
            ])->all();

            $data['completion_photos'] = $buktiPenanganan->map(fn ($a) => [
                'id'      => $a->id,
                'url'     => $a->url,
                'caption' => $a->caption,
            ])->all();

            $data['status_history'] = $this->statusHistory
                ->sortBy('created_at')
                ->values()
                ->map(fn ($h) => [
                    'id'               => $h->id,
                    'old_status'       => $h->old_status,
                    'new_status'       => $h->new_status,
                    'new_status_label' => self::STATUS_LABELS[$h->new_status] ?? $h->new_status,
                    'note'             => $h->note,
                    'created_at'       => $h->created_at,
                    'changed_by_name'  => $h->changer?->full_name,
                ])->all();

            // Alasan ditolak (riwayat terbaru dengan new_status = 'ditolak')
            $data['rejection_reason'] = $this->status === 'ditolak'
                ? $this->statusHistory->where('new_status', 'ditolak')->sortByDesc('created_at')->first()?->note
                : null;

            // Catatan penyelesaian
            $data['completion_note'] = $this->status === 'selesai'
                ? $this->statusHistory->where('new_status', 'selesai')->sortByDesc('created_at')->first()?->note
                : null;
        }

        return $data;
    }
}
