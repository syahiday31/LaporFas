<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use Illuminate\Http\JsonResponse;

class CategoryController extends Controller
{
    /**
     * Daftar kategori aktif (Lainnya selalu di akhir).
     */
    public function index(): JsonResponse
    {
        $categories = Category::where('is_active', true)
            ->orderByRaw("CASE WHEN name = 'Lainnya' THEN 1 ELSE 0 END")
            ->orderBy('name')
            ->get(['id', 'name', 'description']);

        return response()->json([
            'success' => true,
            'message' => 'Daftar kategori berhasil diambil.',
            'data'    => $categories,
        ]);
    }
}
