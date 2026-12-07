<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use App\Models\Country;
use App\Models\GoGroup;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class GoGroupController extends Controller
{
    public function index(Request $request)
    {
        $query = GoGroup::with(['seller:id,name', 'country:id,name,code', 'category:id,name'])
            ->withCount('members');

        if ($request->filled('country_id')) {
            $query->where('country_id', $request->country_id);
        }

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        if ($request->filled('search')) {
            $query->where('name', 'like', '%' . $request->search . '%');
        }

        return response()->json([
            'countries' => Country::all(),
            'categories' => Category::all(),
            'groups' => $query->orderByDesc('rating')->get(),
        ]);
    }

    public function show(GoGroup $goGroup)
    {
        $goGroup->load(['seller:id,name', 'country:id,name,code', 'category:id,name', 'photos'])
                ->loadCount('members');

        return response()->json(['group' => $goGroup]);
    }

    public function join(Request $request, GoGroup $goGroup)
    {
        $goGroup->members()->syncWithoutDetaching([$request->user()->id]);

        return response()->json([
            'message' => 'Berhasil bergabung ke ' . $goGroup->name,
            'members_count' => $goGroup->members()->count(),
        ]);
    }

    public function leave(Request $request, GoGroup $goGroup)
    {
        $goGroup->members()->detach($request->user()->id);

        return response()->json([
            'message' => 'Berhasil keluar dari ' . $goGroup->name,
            'members_count' => $goGroup->members()->count(),
        ]);
    }

    // Upload / Ganti Foto Profil GO (Khusus Seller Pemilik GO)
    public function updateAvatar(Request $request, GoGroup $goGroup)
    {
        if ($goGroup->seller_id !== $request->user()->id) {
            return response()->json(['message' => 'Hanya seller pemilik GO yang dapat mengubah foto profil.'], 403);
        }

        $request->validate([
            'avatar' => 'required|image|mimes:jpg,jpeg,png|max:5120',
        ]);

        if ($goGroup->avatar_path) {
            Storage::disk('public')->delete($goGroup->avatar_path);
        }

        $path = $request->file('avatar')->store('go_avatars', 'public');
        $goGroup->update(['avatar_path' => $path]);

        return response()->json([
            'message' => 'Foto profil GO berhasil diperbarui.',
            'avatar_url' => $goGroup->avatar_url,
        ]);
    }

    // Tambah Foto ke Galeri GO (Khusus Seller Pemilik GO)
    public function addPhoto(Request $request, GoGroup $goGroup)
    {
        if ($goGroup->seller_id !== $request->user()->id) {
            return response()->json(['message' => 'Hanya seller pemilik GO yang dapat menambah foto galeri.'], 403);
        }

        $validated = $request->validate([
            'photo' => 'required|image|mimes:jpg,jpeg,png|max:5120',
            'caption' => 'nullable|string|max:255',
        ]);

        $path = $request->file('photo')->store('go_galleries', 'public');

        $photo = $goGroup->photos()->create([
            'photo_path' => $path,
            'caption' => $validated['caption'] ?? null,
        ]);

        return response()->json([
            'message' => 'Foto berhasil ditambahkan ke galeri GO.',
            'photo' => $photo,
        ], 201);
    }
}