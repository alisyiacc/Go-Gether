<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\GoGroupController;
use App\Http\Controllers\Api\HomeInfoController;
use App\Http\Controllers\Api\MessageController;
use App\Http\Controllers\Api\ReviewController;
use App\Http\Controllers\Api\SellerController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// Public routes (tanpa login)
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::get('/go-groups', [GoGroupController::class, 'index']);
Route::get('/go-groups/{goGroup}', [GoGroupController::class, 'show']);
Route::get('/go-groups/{goGroup}/reviews', [ReviewController::class, 'index']);
Route::get('/events', [HomeInfoController::class, 'events']);

// Protected routes (wajib token Sanctum)
Route::middleware('auth:sanctum')->group(function () {
    // Auth & Profil
    Route::get('/me', [AuthController::class, 'me']);
    Route::get('/user', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::put('/user/profile', function (Request $request) {
        $request->validate(['name' => 'required|string|max:255']);
        $request->user()->update(['name' => $request->name]);
        return response()->json(['data' => $request->user()]);
    });

    // GO Groups
    Route::post('/go-groups/{goGroup}/join', [GoGroupController::class, 'join']);
    Route::post('/go-groups/{goGroup}/leave', [GoGroupController::class, 'leave']);
    Route::post('/go-groups/{goGroup}/avatar', [GoGroupController::class, 'updateAvatar']);
    Route::post('/go-groups/{goGroup}/photos', [GoGroupController::class, 'addPhoto']);

    // Chat / Messages
    Route::get('/go-groups/{goGroup}/messages', [MessageController::class, 'index']);
    Route::post('/go-groups/{goGroup}/messages', [MessageController::class, 'store']);

    // Reviews
    Route::post('/go-groups/{goGroup}/reviews', [ReviewController::class, 'store']);

    // Seller & Buat GO Baru
    Route::post('/seller/register', [SellerController::class, 'registerSeller']);
    Route::post('/seller/go-groups', [SellerController::class, 'createGoGroup']);

    // Notifikasi
    Route::get('/notifications', [HomeInfoController::class, 'notifications']);
    Route::post('/notifications/read-all', [HomeInfoController::class, 'markAllRead']);
});