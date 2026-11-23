<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Profile;
use App\Models\Report;
use App\Models\ReportStatusHistory;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Schema;

class DemoReportSeeder extends Seeder
{
    public function run(): void
    {
        if (Schema::hasTable('categories') && Category::count() === 0) {
            $this->call(CategorySeeder::class);
        }

        $owner = $this->findOwner();
        if ($owner === null) {
            $this->command->error('Belum ada akun warga.');
            return;
        }

        if (Report::where('reporter_id', $owner->id)
            ->where('description', 'like', '[Demo]%')
            ->exists()) {
            $this->command->info('Data demo laporan sudah ada. Seeder dilewati.');
            return;
        }

        $admin = Profile::where('role', 'admin')
            ->orderBy('created_at')
            ->first();
        $changedBy = $admin?->id ?? $owner->id;

        $reports = [
            [
                'category' => 'Jalan Berlubang',
                'address' => 'Jl. Ahmad Yani No. 12',
                'description' => '[Demo] Lubang sedalam sekitar 20 cm di depan sekolah, berbahaya bagi pengendara motor.',
                'latitude' => '-6.3000000',
                'longitude' => '107.2900000',
                'status' => 'menunggu_verifikasi',
                'history' => [
                    [null, 'menunggu_verifikasi', 'Laporan dikirim oleh warga.'],
                ],
                'offset_days' => 0,
            ],
            [
                'category' => 'Lampu Jalan Mati',
                'address' => 'Jl. Merdeka No. 45',
                'description' => '[Demo] Lampu penerangan jalan di depan kompleks tidak menyala.',
                'latitude' => '-6.3050000',
                'longitude' => '107.3000000',
                'status' => 'diproses',
                'history' => [
                    [null, 'menunggu_verifikasi', 'Laporan dikirim oleh warga.'],
                    ['menunggu_verifikasi', 'diproses', 'Petugas sedang menuju lokasi.'],
                ],
                'offset_days' => 2,
            ],
            [
                'category' => 'Drainase Tersumbat',
                'address' => 'Gg. Harapan No. 12',
                'description' => '[Demo] Saluran air tersumbat dan menyebabkan genangan saat hujan.',
                'latitude' => '-6.3150000',
                'longitude' => '107.3100000',
                'status' => 'selesai',
                'history' => [
                    [null, 'menunggu_verifikasi', 'Laporan dikirim oleh warga.'],
                    ['menunggu_verifikasi', 'diproses', 'Petugas sedang menuju lokasi.'],
                    ['diproses', 'selesai', 'Saluran sudah dibersihkan.'],
                ],
                'offset_days' => 4,
            ],
            [
                'category' => 'Fasilitas Taman',
                'address' => 'Taman Kota Raya',
                'description' => '[Demo] Kursi taman rusak dan membahayakan pengunjung.',
                'latitude' => '-6.3300000',
                'longitude' => '107.3300000',
                'status' => 'ditolak',
                'history' => [
                    [null, 'menunggu_verifikasi', 'Laporan dikirim oleh warga.'],
                    ['menunggu_verifikasi', 'ditolak', 'Lokasi tidak termasuk fasilitas umum yang ditangani.'],
                ],
                'offset_days' => 6,
            ],
        ];

        $now = Carbon::now();

        foreach ($reports as $data) {
            $category = Category::where('name', $data['category'])->first();
            if ($category === null) {
                continue;
            }

            $createdAt = $now->copy()->subDays($data['offset_days']);
            $report = Report::create([
                'reporter_id' => $owner->id,
                'category_id' => $category->id,
                'description' => $data['description'],
                'latitude' => $data['latitude'],
                'longitude' => $data['longitude'],
                'address' => $data['address'],
                'status' => $data['status'],
            ]);
            $report->created_at = $createdAt;
            $report->updated_at = $createdAt;
            $report->save();

            foreach ($data['history'] as $index => $history) {
                $historyCreatedAt = $createdAt->copy()->addHours($index);
                $statusHistory = ReportStatusHistory::create([
                    'report_id' => $report->id,
                    'changed_by' => $changedBy,
                    'old_status' => $history[0],
                    'new_status' => $history[1],
                    'note' => $history[2],
                ]);
                $statusHistory->created_at = $historyCreatedAt;
                $statusHistory->save();
            }
        }

        $this->command->info('Data demo laporan berhasil dibuat.');
    }

    private function findOwner(): ?Profile
    {
        $demoEmail = trim((string) env('DEMO_EMAIL', ''));

        if ($demoEmail !== '') {
            $user = User::where('email', $demoEmail)->first();
            if ($user !== null) {
                $profile = Profile::find($user->id);
                if ($profile !== null) {
                    return $profile;
                }
            }

            return null;
        }

        return Profile::where('role', 'warga')
            ->orderBy('created_at')
            ->first();
    }
}
