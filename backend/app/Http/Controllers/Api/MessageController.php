<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GoGroup;
use Illuminate\Http\Request;

class MessageController extends Controller
{
    // Ambil semua riwayat pesan di dalam 1 grup GO
    public function index(Request $request, GoGroup $goGroup)
    {
        $user = $request->user();

        // Pastikan hanya anggota grup atau seller grup yang bisa membaca chat
        $isMember = $goGroup->members()->where('user_id', $user->id)->exists();
        $isSeller = $goGroup->seller_id === $user->id;

        if (! $isMember && ! $isSeller) {
            return response()->json([
                'message' => 'Kamu harus bergabung ke grup ini terlebih dahulu untuk melihat chat.',
            ], 403);
        }

        $messages = $goGroup->messages()
            ->with('user:id,name')
            ->orderBy('created_at', 'asc')
            ->get();

        return response()->json([
            'messages' => $messages,
        ]);
    }

    // Kirim pesan teks baru ke grup GO
    public function store(Request $request, GoGroup $goGroup)
    {
        $user = $request->user();

        $isMember = $goGroup->members()->where('user_id', $user->id)->exists();
        $isSeller = $goGroup->seller_id === $user->id;

        if (! $isMember && ! $isSeller) {
            return response()->json([
                'message' => 'Kamu harus bergabung ke grup ini terlebih dahulu untuk mengirim pesan.',
            ], 403);
        }

        $validated = $request->validate([
            'body' => 'required|string|max:2000',
        ]);

        $message = $goGroup->messages()->create([
            'user_id' => $user->id,
            'body' => $validated['body'],
        ]);

        $message->load('user:id,name');

        return response()->json([
            'message' => 'Pesan terkirim',
            'data' => $message,
        ], 201);
    }
}