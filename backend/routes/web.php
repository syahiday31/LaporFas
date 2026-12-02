<?php

use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;

Route::get('/', function () {
    return view('welcome');
});

// Fallback penyajian file publik jika symlink public/storage belum tersedia/bermasalah.
Route::get('/storage/{path}', function (string $path) {
    $cleanPath = ltrim(str_replace('\\', '/', $path), '/');
    if (str_contains($cleanPath, '..') || !Storage::disk('public')->exists($cleanPath)) {
        abort(404);
    }

    return Storage::disk('public')->response($cleanPath);
})->where('path', '.*');
