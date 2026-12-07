<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GoGroup;
use Illuminate\Http\Request;

class MessageController extends Controller
{
    public function index(Request $request, GoGroup $goGroup)
    {
        $user = $request->user();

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

    // Kirim pesan teks dan/atau foto ke grup GO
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
            'body' => 'required_without:image|nullable|string|max:2000',
            'image' => 'required_without:body|nullable|image|mimes:jpg,jpeg,png|max:5120',
        ]);

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('chat_images', 'public');
        }

        $message = $goGroup->messages()->create([
            'user_id' => $user->id,
            'body' => $validated['body'] ?? null,
            'image_path' => $imagePath,
        ]);

        $message->load('user:id,name');

        return response()->json([
            'message' => 'Pesan terkirim',
            'data' => $message,
        ], 201);
    }
}