<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\GoGroup;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    // Susun data user + status seller + GO milik & GO yang diikuti
    private function buildUserPayload(User $user): array
    {
        $isSeller = $user->sellerApplication()->exists()
            || $user->managedGoGroups()->exists();

        $ownedGroups = $user->managedGoGroups()
            ->with(['country', 'category', 'seller:id,name'])
            ->withCount('members')
            ->get();

        $joinedGroups = GoGroup::where('seller_id', '!=', $user->id)
            ->whereHas('members', function ($q) use ($user) {
                $q->where('user_id', $user->id);
            })
            ->with(['country', 'category', 'seller:id,name'])
            ->withCount('members')
            ->get();

        return [
            'user' => $user,
            'is_seller' => $isSeller,
            'owned_groups' => $ownedGroups,
            'joined_groups' => $joinedGroups,
        ];
    }

    // 1. Register Akun Baru
    public function register(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:6|confirmed',
        ]);

        $user = User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'password' => Hash::make($validated['password']),
        ]);

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json(array_merge(
            ['message' => 'Registrasi berhasil', 'token' => $token],
            $this->buildUserPayload($user)
        ), 201);
    }

    // 2. Login
    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required',
        ]);

        $user = User::where('email', $request->email)->first();

        if (! $user || ! Hash::check($request->password, $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['Email atau password salah.'],
            ]);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json(array_merge(
            ['message' => 'Login berhasil', 'token' => $token],
            $this->buildUserPayload($user)
        ));
    }

    // 3. Cek Profil User yang Sedang Login (GET /api/me)
    public function me(Request $request)
    {
        return response()->json($this->buildUserPayload($request->user()));
    }

    // 4. Logout (Hapus Token)
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil',
        ]);
    }
}