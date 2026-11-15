<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ReportAttachment extends Model
{
    use HasUuids;

    public $timestamps = false;

    protected $fillable = [
        'report_id',
        'uploaded_by',
        'file_url',
        'attachment_type',
        'caption',
    ];

    public function report(): BelongsTo
    {
        return $this->belongsTo(Report::class);
    }

    public function uploader(): BelongsTo
    {
        return $this->belongsTo(
            Profile::class,
            'uploaded_by'
        );
    }
}
