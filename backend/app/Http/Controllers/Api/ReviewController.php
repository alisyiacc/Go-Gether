<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GoGroup;
use Illuminate\Http\Request;

class ReviewController extends Controller
{
    // Lihat daftar ulasan untuk 1 grup GO (Publik)
    public function index(GoGroup $goGroup)
    {
        $reviews = $goGroup->reviews()
            ->with('user:id,name')
            ->latest()
            ->get();

        return response()->json([
            'rating' => $goGroup->rating,
            'reviews_count' => $goGroup->reviews_count,
            'reviews' => $reviews,
        ]);
    }

    // Kirim / Perbarui Ulasan untuk 1 grup GO (Khusus Anggota Grup)
    public function store(Request $request, GoGroup $goGroup)
    {
        $user = $request->user();

        if ($goGroup->seller_id === $user->id) {
            return response()->json([
                'message' => 'Seller tidak dapat mengulas grup GO miliknya sendiri.',
            ], 403);
        }

        $isMember = $goGroup->members()->where('user_id', $user->id)->exists();
        if (! $isMember) {
            return response()->json([
                'message' => 'Kamu harus bergabung ke grup ini terlebih dahulu untuk memberi ulasan.',
            ], 403);
        }

        $validated = $request->validate([
            'rating' => 'required|integer|min:1|max:5',
            'comment' => 'nullable|string|max:1000',
        ]);

        // Simpan atau perbarui ulasan milik user tersebut
        $review = $goGroup->reviews()->updateOrCreate(
            ['user_id' => $user->id],
            [
                'rating' => $validated['rating'],
                'comment' => $validated['comment'] ?? null,
            ]
        );

        // Hitung ulang rata-rata rating & total ulasan grup GO
        $avgRating = round($goGroup->reviews()->avg('rating'), 2);
        $totalReviews = $goGroup->reviews()->count();

        $goGroup->update([
            'rating' => $avgRating,
            'reviews_count' => $totalReviews,
        ]);

        $review->load('user:id,name');

        return response()->json([
            'message' => 'Ulasan berhasil disimpan.',
            'review' => $review,
            'group_rating' => $goGroup->rating,
            'reviews_count' => $goGroup->reviews_count,
        ], 201);
    }
}