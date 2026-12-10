
<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\GoogleAuthController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PasswordController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\LegalAcceptanceController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\ReportController;

// Endpoint publik
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/google-login', [
    GoogleAuthController::class,
    'login'
])->middleware('throttle:10,1');
Route::post('/forgot-password', [
    PasswordController::class,
    'forgotPassword'
]);

Route::post('/reset-password', [
    PasswordController::class,
    'resetPassword'
]);

// Endpoint yang membutuhkan autentikasi
Route::middleware('auth:sanctum')->group(function () {

    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/me', [AuthController::class, 'me']);

    Route::get('/profile', [ProfileController::class, 'show']);

    Route::put('/profile', [ProfileController::class, 'update']);

    Route::get('/legal-acceptances', [
        LegalAcceptanceController::class,
        'index'
    ]);

    // Modul Warga
    Route::get('/categories', [CategoryController::class, 'index']);
    Route::get('/reports', [ReportController::class, 'index']);
    Route::get('/reports/{report}', [ReportController::class, 'show']);
    Route::get('/admin/reports', [ReportController::class, 'adminIndex']);
    Route::get('/admin/reports/{report}', [ReportController::class, 'adminShow']);
    Route::put('/admin/reports/{report}/status', [ReportController::class, 'adminUpdateStatus']);
    Route::post('/admin/reports/{report}/complete', [ReportController::class, 'adminComplete']);
    Route::post('/reports', [ReportController::class, 'store']);
});

Route::get('/health', function () {
    return response()->json([
        'status' => 'ok',
        'message' => 'LaporFas API is running',
    ]);
});
