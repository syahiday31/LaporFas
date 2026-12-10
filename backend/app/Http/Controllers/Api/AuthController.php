<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Profile;
use App\Models\LegalAcceptance;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    /**
     * REGISTRASI PENGGUNA
     */
    public function register(Request $request)
    {
        $validated = $request->validate([
            'full_name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'unique:users,email'],
            'phone' => ['required', 'string', 'max:20', 'unique:profiles,phone'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],

            'terms_accepted' => ['required', 'accepted'],
            'privacy_accepted' => ['required', 'accepted'],
        ]);

        $user = DB::transaction(function () use ($validated) {

            // Membuat akun
            $user = User::create([
                'email' => $validated['email'],
                'password' => $validated['password'],
            ]);

            // Membuat profil
            Profile::create([
                'id' => $user->id,
                'full_name' => $validated['full_name'],
                'phone' => $validated['phone'],
                'role' => 'warga',
            ]);

            // Menyimpan persetujuan Terms
            LegalAcceptance::create([
                'user_id' => $user->id,
                'document_type' => 'terms',
                'document_version' => '1.0',
                'new_status' => 'accepted',
                'accepted_at' => now(),
            ]);

            // Menyimpan persetujuan Privacy
            LegalAcceptance::create([
                'user_id' => $user->id,
                'document_type' => 'privacy',
                'document_version' => '1.0',
                'new_status' => 'accepted',
                'accepted_at' => now(),
            ]);

            return $user;
        });

        $token = $user->createToken('mobile')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Registrasi berhasil.',
            'data' => [
                'user' => $user->load('profile'),
                'token' => $token,
            ],
        ], 201);
    }

    /**
     * LOGIN EMAIL ATAU NOMOR TELEPON
     */
    public function login(Request $request)
    {
        $validated = $request->validate([
            'identifier' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        $identifier = $validated['identifier'];

        $user = User::where('email', $identifier)
            ->orWhereHas('profile', function ($query) use ($identifier) {
                $query->where('phone', $identifier);
            })
            ->first();

        if (!$user || !Hash::check($validated['password'], $user->password)) {
            throw ValidationException::withMessages([
                'identifier' => ['Email, nomor telepon, atau password salah.'],
            ]);
        }

        $token = $user->createToken('mobile')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil.',
            'data' => [
                'user' => $user->load('profile'),
                'token' => $token,
            ],
        ]);
    }

    /**
     * LOGOUT
     */
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Logout berhasil.',
        ]);
    }

    /**
     * MENDAPATKAN DATA PENGGUNA LOGIN
     */
    public function me(Request $request)
    {
        $user = $request->user()->load([
            'profile',
            'legalAcceptances',
        ]);

        return response()->json([
            'success' => true,
            'data' => $user,
        ]);
    }
}
