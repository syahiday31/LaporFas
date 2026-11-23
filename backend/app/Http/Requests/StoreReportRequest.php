<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreReportRequest extends FormRequest
{
    /**
     * Hanya warga yang boleh membuat laporan.
     */
    public function authorize(): bool
    {
        return $this->user()?->profile?->role === 'warga';
    }

    /**
     * Response khusus jika otorisasi gagal.
     */
    protected function failedAuthorization()
    {
        abort(response()->json([
            'success' => false,
            'message' => 'Hanya warga yang dapat membuat laporan.',
        ], 403));
    }

    /**
     * Aturan validasi.
     */
    public function rules(): array
    {
        return [
            'category_id' => ['required', 'uuid', 'exists:categories,id,is_active,1'],
            'description' => ['required', 'string', 'min:10', 'max:500'],
            'latitude'    => ['required', 'numeric', 'between:-11,6'],
            'longitude'   => ['required', 'numeric', 'between:95,141'],
            'address'     => ['nullable', 'string', 'max:500'],
            'photos'      => ['required', 'array', 'min:1', 'max:3'],
            'photos.*'    => ['file', 'mimes:jpg,jpeg,png', 'max:2048'],
        ];
    }

    /**
     * Pesan validasi Bahasa Indonesia.
     */
    public function messages(): array
    {
        return [
            'category_id.required' => 'Pilih kategori laporan terlebih dahulu.',
            'category_id.uuid'     => 'Kategori tidak valid.',
            'category_id.exists'   => 'Kategori tidak valid.',

            'description.required' => 'Deskripsi wajib diisi.',
            'description.min'      => 'Deskripsi minimal 10 karakter.',
            'description.max'      => 'Deskripsi maksimal 500 karakter.',

            'latitude.required'  => 'Lokasi laporan wajib ditentukan.',
            'latitude.numeric'   => 'Lokasi laporan wajib ditentukan.',
            'latitude.between'   => 'Lokasi harus berada di wilayah Indonesia.',

            'longitude.required' => 'Lokasi laporan wajib ditentukan.',
            'longitude.numeric'  => 'Lokasi laporan wajib ditentukan.',
            'longitude.between'  => 'Lokasi harus berada di wilayah Indonesia.',

            'photos.required' => 'Unggah minimal 1 foto.',
            'photos.min'      => 'Unggah minimal 1 foto.',
            'photos.max'      => 'Maksimal 3 foto.',

            'photos.*.file'  => 'Foto harus berupa file yang valid.',
            'photos.*.mimes' => 'Foto harus berformat JPG atau PNG.',
            'photos.*.max'   => 'Ukuran foto maksimal 2 MB.',
        ];
    }

    /**
     * Trim deskripsi sebelum validasi.
     */
    protected function prepareForValidation(): void
    {
        if ($this->has('description')) {
            $this->merge([
                'description' => trim($this->description),
            ]);
        }
    }
}
