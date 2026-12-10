<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('legal_acceptance', function (Blueprint $table) {
            $table->uuid('id')->primary();

            $table->foreignUuid('user_id')
                ->constrained('users')
                ->cascadeOnDelete();

            $table->enum('document_type', [
                'terms',
                'privacy'
            ]);

            $table->string('document_version');
            $table->string('new_status');
            $table->timestampTz('accepted_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('legal_acceptance');
    }
};
