<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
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

    protected $appends = ['url'];

    /**
     * Accessor: URL publik dari file attachment.
     */
    protected function url(): Attribute
    {
        return Attribute::get(function () {
            if ($this->file_url && str_starts_with($this->file_url, 'http')) {
                return $this->file_url;
            }

            return url('storage/' . $this->file_url);
        });
    }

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
