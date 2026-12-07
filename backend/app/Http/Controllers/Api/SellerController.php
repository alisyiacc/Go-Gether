<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GoGroup;
use App\Models\SellerApplication;
use Illuminate\Http\Request;

class SellerController extends Controller
{
    // 1. Daftar sebagai Seller + Upload Foto KTP ke Disk Privat
    public function registerSeller(Request $request)
    {
        $user = $request->user();

        if ($user->sellerApplication()->exists()) {
            return response()->json([
                'message' => 'Kamu sudah terdaftar sebagai seller.',
                'application' => $user->sellerApplication,
            ], 409);
        }

        $validated = $request->validate([
            'full_name' => 'required|string|max:255',
            'nik' => 'required|string|size:16',
            'ktp_photo' => 'required|image|mimes:jpg,jpeg,png|max:5120', // Maks 5MB
        ]);

        // Simpan ke disk 'local' (storage/app/private/ktp_photos) -> Privat, tidak bisa diakses URL publik
        $ktpPath = $request->file('ktp_photo')->store('ktp_photos', 'local');

        $application = SellerApplication::create([
            'user_id' => $user->id,
            'full_name' => $validated['full_name'],
            'nik' => $validated['nik'],
            'ktp_path' => $ktpPath,
            'status' => 'approved',
        ]);

        return response()->json([
            'message' => 'Pendaftaran seller berhasil dan akun seller aktif.',
            'application' => $application,
        ], 201);
    }

    // 2. Buat Grup GO Baru (Khusus User yang Sudah Terdaftar sebagai Seller)
    public function createGoGroup(Request $request)
    {
        $user = $request->user();
        $application = $user->sellerApplication;

        if (! $application || $application->status !== 'approved') {
            return response()->json([
                'message' => 'Kamu harus mendaftar dan terverifikasi sebagai seller terlebih dahulu.',
            ], 403);
        }

        $validated = $request->validate([
            'name' => 'required|string|max:100',
            'country_id' => 'required|exists:countries,id',
            'category_id' => 'required|exists:categories,id',
            'initials' => 'required|string|max:5',
            'avatar_color' => 'nullable|string|max:20',
            'description' => 'nullable|string|max:1000',
        ]);

        $goGroup = GoGroup::create([
            'seller_id' => $user->id,
            'country_id' => $validated['country_id'],
            'category_id' => $validated['category_id'],
            'name' => $validated['name'],
            'initials' => strtoupper($validated['initials']),
            'avatar_color' => $validated['avatar_color'] ?? '#D9F99D',
            'description' => $validated['description'] ?? null,
        ]);

        $goGroup->load(['seller:id,name', 'country:id,name,code', 'category:id,name']);

        return response()->json([
            'message' => 'Grup GO baru berhasil dibuat!',
            'group' => $goGroup,
        ], 201);
    }
}