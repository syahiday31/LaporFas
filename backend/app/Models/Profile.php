<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Profile extends Model
{
    protected $primaryKey = 'id';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = [
        'id',
        'full_name',
        'phone',
        'role',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id', 'id');
    }

    public function reports(): HasMany
    {
        return $this->hasMany(Report::class, 'reporter_id');
    }

    public function uploadedAttachments(): HasMany
    {
        return $this->hasMany(
            ReportAttachment::class,
            'uploaded_by'
        );
    }

    public function statusChanges(): HasMany
    {
        return $this->hasMany(
            ReportStatusHistory::class,
            'changed_by'
        );
    }
}
