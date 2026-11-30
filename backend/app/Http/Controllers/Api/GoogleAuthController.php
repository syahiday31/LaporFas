<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Profile;
use App\Models\LegalAcceptance;
use Google\Client as GoogleClient;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class GoogleAuthController extends Controller
{
    public function login(Request $request)
    {
        $validated = $request->validate([
            'id_token' => ['required', 'string'],
            'phone' => ['sometimes', 'nullable', 'string', 'max:20'],
            'terms_accepted' => ['sometimes', 'boolean'],
            'privacy_accepted' => ['sometimes', 'boolean'],
        ]);

        // 1. Periksa konfigurasi Google
        $clientId = config('services.google.client_id');

        if (!$clientId) {
            return response()->json([
                'success' => false,
                'message' => 'Google OAuth belum dikonfigurasi.',
            ], 503);
        }

        // 2. Verifikasi Google ID Token
        try {
            $client = new GoogleClient([
                'client_id' => $clientId,
            ]);

            $googleUser = $client->verifyIdToken(
                $validated['id_token']
            );
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal memverifikasi token Google.',
            ], 401);
        }

        if (
            !$googleUser ||
            empty($googleUser['sub']) ||
            empty($googleUser['email']) ||
            !filter_var(
                $googleUser['email_verified'] ?? false,
                FILTER_VALIDATE_BOOLEAN
            )
        ) {
            return response()->json([
                'success' => false,
                'message' => 'Google ID Token tidak valid.',
            ], 401);
        }

        $googleId = $googleUser['sub'];
        $email = Str::lower($googleUser['email']);

        // 3. Cari akun yang sudah terhubung dengan Google
        $user = User::where('google_id', $googleId)
            ->first();

        if ($user) {
            if (!$user->profile) {
                return $this->completeProfile(
                    $request,
                    $user,
                    $googleUser
                );
            }

            return $this->createSession($user);
        }

        // Google has verified ownership of this email, so link the existing account.
        $existingUser = User::whereRaw('LOWER(email) = ?', [$email])->first();

        if ($existingUser) {
            if ($existingUser->google_id && $existingUser->google_id !== $googleId) {
                return response()->json([
                    'success' => false,
                    'code' => 'EMAIL_ALREADY_REGISTERED',
                    'message' => 'Email sudah terhubung dengan akun Google lain.',
                ], 409);
            }

            $existingUser->google_id = $googleId;
            $existingUser->save();

            return $this->createSession($existingUser);
        }

        // 5. Akun baru memerlukan nomor telepon dan persetujuan.
        if (empty($validated['phone'])) {
            return response()->json([
                'success' => false,
                'code' => 'PHONE_REQUIRED',
                'message' => 'Nomor telepon diperlukan untuk membuat profil.',
            ], 409);
        }

        $request->validate([
            'phone' => [
                'required',
                'string',
                'max:20',
                'unique:profiles,phone',
            ],
            'terms_accepted' => ['required', 'accepted'],
            'privacy_accepted' => ['required', 'accepted'],
        ]);

        // 6. Buat user dan profile
        $user = DB::transaction(function () use (
            $googleUser,
            $googleId,
            $email,
            $validated
        ) {
            $user = User::create([
                'email' => $email,
                'password' => Str::random(64),
                'google_id' => $googleId,
                'email_verified_at' => now(),
            ]);

            Profile::create([
                'id' => $user->id,
                'full_name' => $googleUser['name']
                    ?? Str::before($email, '@'),
                'phone' => $validated['phone'],
                'role' => 'warga',
            ]);

            LegalAcceptance::create([
                'user_id' => $user->id,
                'document_type' => 'terms',
                'document_version' => '1.0',
                'new_status' => 'accepted',
                'accepted_at' => now(),
            ]);

            LegalAcceptance::create([
                'user_id' => $user->id,
                'document_type' => 'privacy',
                'document_version' => '1.0',
                'new_status' => 'accepted',
                'accepted_at' => now(),
            ]);

            return $user;
        });

        return $this->createSession($user);
    }

    private function completeProfile(
        Request $request,
        User $user,
        array $googleUser
    ) {
        $validated = $request->validate([
            'phone' => [
                'required',
                'string',
                'max:20',
                'unique:profiles,phone',
            ],
            'terms_accepted' => ['required', 'accepted'],
            'privacy_accepted' => ['required', 'accepted'],
        ]);

        DB::transaction(function () use (
            $user,
            $googleUser,
            $validated
        ) {
            Profile::create([
                'id' => $user->id,
                'full_name' => $googleUser['name']
                    ?? Str::before($user->email, '@'),
                'phone' => $validated['phone'],
                'role' => 'warga',
            ]);

            LegalAcceptance::create([
                'user_id' => $user->id,
                'document_type' => 'terms',
                'document_version' => '1.0',
                'new_status' => 'accepted',
                'accepted_at' => now(),
            ]);

            LegalAcceptance::create([
                'user_id' => $user->id,
                'document_type' => 'privacy',
                'document_version' => '1.0',
                'new_status' => 'accepted',
                'accepted_at' => now(),
            ]);
        });

        return $this->createSession($user);
    }

    private function createSession(User $user)
    {
        $token = $user->createToken(
            'laporfas-google'
        )->plainTextToken;

        $user->load('profile');

        return response()->json([
            'success' => true,
            'message' => 'Login Google berhasil.',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'email' => $user->email,
                    'profile' => [
                        'full_name' => $user->profile->full_name,
                        'phone' => $user->profile->phone,
                        'role' => $user->profile->role,
                    ],
                ],
                'token' => $token,
            ],
        ]);
    }
}
