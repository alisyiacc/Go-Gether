<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\GoGroupController;
use App\Http\Controllers\Api\HomeInfoController;
use App\Http\Controllers\Api\MessageController;
use App\Http\Controllers\Api\ReviewController;
use App\Http\Controllers\Api\SellerController;
use Illuminate\Support\Facades\Route;

// Publik
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::get('/go-groups', [GoGroupController::class, 'index']);
Route::get('/go-groups/{goGroup}', [GoGroupController::class, 'show']);
Route::get('/go-groups/{goGroup}/reviews', [ReviewController::class, 'index']);
Route::get('/popup-events', [HomeInfoController::class, 'events']);

// Terproteksi (Wajib Login / Token)
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::post('/go-groups/{goGroup}/join', [GoGroupController::class, 'join']);
    Route::post('/go-groups/{goGroup}/leave', [GoGroupController::class, 'leave']);

    // Foto Profil GO & Galeri GO
    Route::post('/go-groups/{goGroup}/avatar', [GoGroupController::class, 'updateAvatar']);
    Route::post('/go-groups/{goGroup}/photos', [GoGroupController::class, 'addPhoto']);

    // Chat Teks & Foto Grup GO
    Route::get('/go-groups/{goGroup}/messages', [MessageController::class, 'index']);
    Route::post('/go-groups/{goGroup}/messages', [MessageController::class, 'store']);

    // Ulasan Grup GO
    Route::post('/go-groups/{goGroup}/reviews', [ReviewController::class, 'store']);

    // Daftar Seller & Pembuatan GO
    Route::post('/seller/register', [SellerController::class, 'registerSeller']);
    Route::post('/seller/go-groups', [SellerController::class, 'createGoGroup']);

    // Notifikasi
    Route::get('/notifications', [HomeInfoController::class, 'notifications']);
    Route::post('/notifications/read-all', [HomeInfoController::class, 'markAllRead']);
});