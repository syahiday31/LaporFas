<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('profiles', function (Blueprint $table) {
            $table->uuid('id')->primary();

            $table->foreign('id')
                ->references('id')
                ->on('users')
                ->cascadeOnDelete();

            $table->string('full_name');
            $table->string('phone')->unique();

            $table->enum('role', ['warga', 'admin'])
                ->default('warga');

            $table->timestampsTz();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('profiles');
    }
};
