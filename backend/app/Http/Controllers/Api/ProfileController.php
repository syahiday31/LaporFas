<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class ProfileController extends Controller
{
    /**
     * MELIHAT PROFIL
     */
    public function show(Request $request)
    {
        $user = $request->user()->load('profile');

        return response()->json([
            'success' => true,
            'data' => $user,
        ]);
    }

    /**
     * MEMPERBARUI PROFIL
     */
    public function update(Request $request)
    {
        $user = $request->user();

        $validated = $request->validate([
            'full_name' => ['sometimes', 'required', 'string', 'max:255'],
            'email' => [
                'sometimes',
                'required',
                'email',
                'max:255',
                Rule::unique('users', 'email')->ignore($user->getKey()),
            ],
            'phone' => [
                'sometimes',
                'required',
                'string',
                'max:20',
                Rule::unique('profiles', 'phone')->ignore($user->getKey(), 'id'),
            ],
        ]);

        $profileFields = array_intersect_key(
            $validated,
            array_flip(['full_name', 'phone'])
        );
        $profile = $user->profile;

        if ($profileFields !== [] && $profile === null) {
            return response()->json([
                'success' => false,
                'message' => 'Profil pengguna tidak ditemukan.',
            ], 404);
        }

        DB::transaction(function () use ($user, $validated, $profileFields, $profile): void {
            if (array_key_exists('email', $validated)) {
                $user->update(['email' => $validated['email']]);
            }
            if ($profileFields !== []) {
                $profile->update($profileFields);
            }
        });

        return response()->json([
            'success' => true,
            'message' => 'Profil berhasil diperbarui.',
            'data' => $user->refresh()->load('profile'),
        ]);
    }
}
