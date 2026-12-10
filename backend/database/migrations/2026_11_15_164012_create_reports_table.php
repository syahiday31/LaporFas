<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reports', function (Blueprint $table) {
            $table->uuid('id')->primary();

            $table->foreignUuid('reporter_id')
                ->constrained('profiles')
                ->cascadeOnDelete();

            $table->foreignUuid('category_id')
                ->constrained('categories')
                ->restrictOnDelete();

            $table->text('description');

            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);

            $table->text('address')->nullable();

            $table->enum('status', [
                'menunggu_verifikasi',
                'diproses',
                'selesai',
                'ditolak'
            ])->default('menunggu_verifikasi');

            $table->timestampsTz();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reports');
    }
};
