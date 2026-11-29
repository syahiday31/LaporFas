<?php

namespace Tests\Feature;

use App\Models\Profile;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ProfileApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_authenticated_user_can_update_profile_details(): void
    {
        $user = User::create([
            'email' => 'old@example.com',
            'password' => 'password123',
        ]);
        Profile::create([
            'id' => $user->id,
            'full_name' => 'Nama Lama',
            'phone' => '081234567890',
            'role' => 'warga',
        ]);
        Sanctum::actingAs($user);

        $response = $this->putJson('/api/profile', [
            'full_name' => 'Nama Baru',
            'email' => 'new@example.com',
            'phone' => '081234567891',
        ]);

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.email', 'new@example.com')
            ->assertJsonPath('data.profile.full_name', 'Nama Baru')
            ->assertJsonPath('data.profile.phone', '081234567891')
            ->assertJsonPath('data.profile.role', 'warga');

        $this->assertDatabaseHas('users', [
            'id' => $user->id,
            'email' => 'new@example.com',
        ]);
        $this->assertDatabaseHas('profiles', [
            'id' => $user->id,
            'full_name' => 'Nama Baru',
            'phone' => '081234567891',
        ]);
    }

    public function test_update_rejects_an_email_or_phone_used_by_another_user(): void
    {
        $user = User::create([
            'email' => 'warga@example.com',
            'password' => 'password123',
        ]);
        Profile::create([
            'id' => $user->id,
            'full_name' => 'Warga',
            'phone' => '081111111111',
            'role' => 'warga',
        ]);
        $otherUser = User::create([
            'email' => 'other@example.com',
            'password' => 'password123',
        ]);
        Profile::create([
            'id' => $otherUser->id,
            'full_name' => 'Pengguna Lain',
            'phone' => '082222222222',
            'role' => 'warga',
        ]);
        Sanctum::actingAs($user);

        $this->putJson('/api/profile', [
            'email' => 'other@example.com',
            'phone' => '082222222222',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['email', 'phone']);
    }
}
