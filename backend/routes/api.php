<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\GoGroupController;
use App\Http\Controllers\Api\MessageController;
use Illuminate\Support\Facades\Route;

// Publik
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::get('/go-groups', [GoGroupController::class, 'index']);
Route::get('/go-groups/{goGroup}', [GoGroupController::class, 'show']);

// Terproteksi (Wajib Login / Token)
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::post('/go-groups/{goGroup}/join', [GoGroupController::class, 'join']);
    Route::post('/go-groups/{goGroup}/leave', [GoGroupController::class, 'leave']);

    // Chat Teks Grup GO
    Route::get('/go-groups/{goGroup}/messages', [MessageController::class, 'index']);
    Route::post('/go-groups/{goGroup}/messages', [MessageController::class, 'store']);
});