<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Profile;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $this->call(CategorySeeder::class);

        $admin = User::updateOrCreate(
            ['email' => 'admin@admin.com'],
            [
                'password' => Hash::make('password'),
                'email_verified_at' => now(),
            ],
        );

        Profile::updateOrCreate(
            ['id' => $admin->id],
            [
                'full_name' => 'Admin LaporFas',
                'phone' => '080000000001',
                'role' => 'admin',
            ],
        );

        $testUser = User::updateOrCreate(
            ['email' => 'test@example.com'],
            [
                'password' => Hash::make('password'),
                'email_verified_at' => now(),
            ],
        );

        Profile::updateOrCreate(
            ['id' => $testUser->id],
            [
                'full_name' => 'Test User',
                'phone' => '081234567890',
                'role' => 'warga',
            ],
        );
    }
}
