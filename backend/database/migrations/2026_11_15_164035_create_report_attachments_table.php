<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('report_attachments', function (Blueprint $table) {
            $table->uuid('id')->primary();

            $table->foreignUuid('report_id')
                ->constrained('reports')
                ->cascadeOnDelete();

            $table->foreignUuid('uploaded_by')
                ->constrained('profiles')
                ->cascadeOnDelete();

            $table->text('file_url');

            $table->enum('attachment_type', [
                'foto_laporan',
                'bukti_penanganan'
            ]);

            $table->text('caption')->nullable();

            $table->timestampTz('created_at')->useCurrent();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('report_attachments');
    }
};
