<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    /**
     * Seed kategori laporan (idempoten).
     */
    public function run(): void
    {
        $categories = [
            ['name' => 'Jalan Berlubang',    'description' => 'Lubang atau kerusakan pada permukaan jalan.'],
            ['name' => 'Lampu Jalan Mati',   'description' => 'Lampu penerangan jalan umum tidak menyala.'],
            ['name' => 'Drainase Tersumbat', 'description' => 'Saluran air tersumbat atau meluap.'],
            ['name' => 'Rambu Rusak',        'description' => 'Rambu lalu lintas rusak, hilang, atau tidak terbaca.'],
            ['name' => 'Fasilitas Taman',    'description' => 'Kerusakan fasilitas di taman atau ruang publik.'],
            ['name' => 'Lainnya',            'description' => 'Kerusakan fasilitas umum lain yang tidak termasuk kategori di atas.'],
        ];

        foreach ($categories as $cat) {
            Category::updateOrCreate(
                ['name' => $cat['name']],
                [
                    'description' => $cat['description'],
                    'is_active'   => true,
                ]
            );
        }
    }
}
