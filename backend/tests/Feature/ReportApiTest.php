<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Profile;
use App\Models\Report;
use App\Models\ReportAttachment;
use App\Models\ReportStatusHistory;
use App\Models\User;
use Database\Seeders\CategorySeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ReportApiTest extends TestCase
{
    use RefreshDatabase;

    /**
     * Buat user warga sesuai pola AuthController::register.
     */
    private function createWarga(array $overrides = []): User
    {
        $user = User::create([
            'email'    => $overrides['email'] ?? 'warga@test.com',
            'password' => 'password123',
        ]);

        Profile::create([
            'id'        => $user->id,
            'full_name' => $overrides['full_name'] ?? 'Warga Test',
            'phone'     => $overrides['phone'] ?? '081234567890',
            'role'      => 'warga',
        ]);

        return $user;
    }

    /**
     * Payload valid untuk POST /reports.
     */
    private function validPayload(?string $categoryId = null): array
    {
        $categoryId = $categoryId ?? Category::where('name', 'Jalan Berlubang')->first()->id;

        return [
            'category_id' => $categoryId,
            'description' => 'Jalan berlubang di depan kantor pos, cukup besar.',
            'latitude'    => -6.2000000,
            'longitude'   => 106.8166670,
            'address'     => 'Jl. Merdeka No. 1, Jakarta Pusat',
        ];
    }

    // ─── 1. GET /api/categories ──────────────────────────────

    public function test_categories_returns_active_with_lainnya_last(): void
    {
        $this->seed(CategorySeeder::class);

        $user = $this->createWarga();
        Sanctum::actingAs($user);

        $response = $this->getJson('/api/categories');

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('message', 'Daftar kategori berhasil diambil.');

        $data = $response->json('data');
        $this->assertCount(6, $data);
        $this->assertEquals('Lainnya', end($data)['name']);

        // Pastikan selain Lainnya terurut A-Z
        $names = array_slice(array_column($data, 'name'), 0, 5);
        $sorted = $names;
        sort($sorted);
        $this->assertEquals($sorted, $names);
    }

    // ─── 2. POST /api/reports valid ──────────────────────────

    public function test_store_report_success(): void
    {
        Storage::fake('public');
        $this->seed(CategorySeeder::class);

        $user = $this->createWarga();
        Sanctum::actingAs($user);

        $photos = [
            UploadedFile::fake()->image('foto1.jpg', 800, 600),
            UploadedFile::fake()->image('foto2.png', 800, 600),
        ];

        $response = $this->postJson('/api/reports', array_merge(
            $this->validPayload(),
            ['photos' => $photos]
        ));

        $response->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('message', 'Laporan berhasil dikirim.');

        // Cek database
        $this->assertDatabaseCount('reports', 1);
        $report = Report::first();
        $this->assertEquals('menunggu_verifikasi', $report->status);
        $this->assertEquals($user->id, $report->reporter_id);

        // Cek attachment
        $this->assertDatabaseCount('report_attachments', 2);
        $attachments = ReportAttachment::where('report_id', $report->id)->get();
        $this->assertTrue($attachments->every(fn ($a) => $a->attachment_type === 'foto_laporan'));

        // Cek status history
        $this->assertDatabaseCount('report_status_history', 1);
        $history = ReportStatusHistory::first();
        $this->assertNull($history->old_status);
        $this->assertEquals('menunggu_verifikasi', $history->new_status);

        // Cek file ada di disk fake
        foreach ($attachments as $attachment) {
            Storage::disk('public')->assertExists($attachment->file_url);
        }

        // Cek response mengandung data detail
        $response->assertJsonStructure([
            'data' => ['id', 'photos', 'completion_photos', 'status_history'],
        ]);
    }

    // ─── 3. POST tanpa foto ──────────────────────────────────

    public function test_store_report_without_photos_fails(): void
    {
        Storage::fake('public');
        $this->seed(CategorySeeder::class);

        $user = $this->createWarga();
        Sanctum::actingAs($user);

        $response = $this->postJson('/api/reports', $this->validPayload());

        $response->assertStatus(422)
            ->assertJsonValidationErrors('photos');

        $this->assertStringContainsString(
            'Unggah minimal 1 foto',
            $response->json('errors.photos.0')
        );
    }

    // ─── 4. POST dengan 4 foto ───────────────────────────────

    public function test_store_report_with_four_photos_fails(): void
    {
        Storage::fake('public');
        $this->seed(CategorySeeder::class);

        $user = $this->createWarga();
        Sanctum::actingAs($user);

        $photos = [
            UploadedFile::fake()->image('a.jpg'),
            UploadedFile::fake()->image('b.jpg'),
            UploadedFile::fake()->image('c.jpg'),
            UploadedFile::fake()->image('d.jpg'),
        ];

        $response = $this->postJson('/api/reports', array_merge(
            $this->validPayload(),
            ['photos' => $photos]
        ));

        $response->assertStatus(422)
            ->assertJsonValidationErrors('photos');
    }

    // ─── 5. POST latitude di luar Indonesia ──────────────────

    public function test_store_report_latitude_outside_indonesia_fails(): void
    {
        Storage::fake('public');
        $this->seed(CategorySeeder::class);

        $user = $this->createWarga();
        Sanctum::actingAs($user);

        $payload = array_merge($this->validPayload(), [
            'latitude' => 40,
            'photos'   => [UploadedFile::fake()->image('x.jpg')],
        ]);

        $response = $this->postJson('/api/reports', $payload);

        $response->assertStatus(422)
            ->assertJsonValidationErrors('latitude');

        $this->assertStringContainsString(
            'Lokasi harus berada di wilayah Indonesia',
            $response->json('errors.latitude.0')
        );
    }

    // ─── 6. POST deskripsi 9 karakter ────────────────────────

    public function test_store_report_short_description_fails(): void
    {
        Storage::fake('public');
        $this->seed(CategorySeeder::class);

        $user = $this->createWarga();
        Sanctum::actingAs($user);

        $payload = array_merge($this->validPayload(), [
            'description' => '123456789',
            'photos'      => [UploadedFile::fake()->image('x.jpg')],
        ]);

        $response = $this->postJson('/api/reports', $payload);

        $response->assertStatus(422)
            ->assertJsonValidationErrors('description');

        $this->assertStringContainsString(
            'Deskripsi minimal 10 karakter',
            $response->json('errors.description.0')
        );
    }

    // ─── 7. GET /api/reports ─────────────────────────────────

    public function test_index_reports_own_only_and_status_filter(): void
    {
        Storage::fake('public');
        $this->seed(CategorySeeder::class);

        $user = $this->createWarga();
        $otherUser = $this->createWarga([
            'email'     => 'other@test.com',
            'phone'     => '089999999999',
            'full_name' => 'Other User',
        ]);

        $categoryId = Category::first()->id;

        // Laporan milik user (menunggu_verifikasi)
        $own = Report::create([
            'reporter_id' => $user->id,
            'category_id' => $categoryId,
            'description' => 'Laporan milik user saya sendiri.',
            'latitude'    => -6.2,
            'longitude'   => 106.8,
            'status'      => 'menunggu_verifikasi',
        ]);

        // Laporan milik user lain
        Report::create([
            'reporter_id' => $otherUser->id,
            'category_id' => $categoryId,
            'description' => 'Laporan milik orang lain warga.',
            'latitude'    => -6.2,
            'longitude'   => 106.8,
            'status'      => 'menunggu_verifikasi',
        ]);

        // Laporan milik user (selesai)
        $ownSelesai = Report::create([
            'reporter_id' => $user->id,
            'category_id' => $categoryId,
            'description' => 'Laporan milik user sudah selesai.',
            'latitude'    => -6.2,
            'longitude'   => 106.8,
            'status'      => 'selesai',
        ]);

        Sanctum::actingAs($user);

        // Semua laporan sendiri
        $response = $this->getJson('/api/reports');
        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(2, 'data');

        // Filter status = selesai
        $response = $this->getJson('/api/reports?status=selesai');
        $response->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $ownSelesai->id);

        // Filter status tidak valid
        $response = $this->getJson('/api/reports?status=abc');
        $response->assertStatus(422)
            ->assertJsonPath('message', 'Filter status tidak valid.');
    }

    // ─── 8. GET /api/reports/{id} milik user lain ────────────

    public function test_show_report_of_other_user_returns_404(): void
    {
        Storage::fake('public');
        $this->seed(CategorySeeder::class);

        $user = $this->createWarga();
        $otherUser = $this->createWarga([
            'email'     => 'other2@test.com',
            'phone'     => '089888888888',
            'full_name' => 'Other User 2',
        ]);

        $categoryId = Category::first()->id;

        $otherReport = Report::create([
            'reporter_id' => $otherUser->id,
            'category_id' => $categoryId,
            'description' => 'Laporan milik orang lain testing.',
            'latitude'    => -6.2,
            'longitude'   => 106.8,
            'status'      => 'menunggu_verifikasi',
        ]);

        Sanctum::actingAs($user);

        $response = $this->getJson('/api/reports/' . $otherReport->id);

        $response->assertStatus(404)
            ->assertJsonPath('success', false)
            ->assertJsonPath('message', 'Laporan tidak ditemukan.');
    }

    // ─── 9. Tanpa token -> 401 ───────────────────────────────

    public function test_unauthenticated_requests_return_401(): void
    {
        $this->getJson('/api/categories')->assertStatus(401);
        $this->getJson('/api/reports')->assertStatus(401);
        $this->getJson('/api/reports/some-uuid')->assertStatus(401);
        $this->postJson('/api/reports', [])->assertStatus(401);
    }
}
