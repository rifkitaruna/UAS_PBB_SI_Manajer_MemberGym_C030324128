<?php

use App\Http\Controllers\Api\AuthController;
use Illuminate\Support\Facades\Route;

// Endpoint Public (Bisa diakses tanpa login)
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Endpoint Private (Harus login / membawa token Sanctum)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);
    Route::put('/me', [AuthController::class, 'updateProfile']);

    // Route CRUD Anggota untuk Panel Admin (Diarahkan ke AuthController yang sudah lengkap)
    // Pengaman admin-only sudah ditangani langsung di dalam logika Controller agar tidak memicu Error 500
    Route::get('/customers', [AuthController::class, 'index']);
    Route::post('/customers', [AuthController::class, 'store']);
    Route::put('/customers/{id}', [AuthController::class, 'update']);
    Route::delete('/customers/{id}', [AuthController::class, 'destroy']);
});