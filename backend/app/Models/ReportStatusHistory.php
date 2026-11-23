<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ReportStatusHistory extends Model
{
    use HasUuids;

    protected $table = 'report_status_history';

    public $timestamps = false;

    protected $fillable = [
        'report_id',
        'changed_by',
        'old_status',
        'new_status',
        'note',
    ];

    public function report(): BelongsTo
    {
        return $this->belongsTo(Report::class);
    }

    public function changer(): BelongsTo
    {
        return $this->belongsTo(
            Profile::class,
            'changed_by'
        );
    }
}
