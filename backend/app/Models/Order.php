<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Order extends Model
{
    protected $fillable = [
        'user_id',
        'code',
        'service_snapshot',
        'addons',
        'schedule_date',
        'schedule_time_slot',
        'petugas_pref',
        'address',
        'notes',
        'total',
        'payment_method',
        'va_number',
        'status',
        'service_rating',
        'petugas_rating',
        'review',
    ];

    protected function casts(): array
    {
        return [
            'service_snapshot' => 'array',
            'addons' => 'array',
            'schedule_date' => 'date',
            'total' => 'integer',
            'service_rating' => 'integer',
            'petugas_rating' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}