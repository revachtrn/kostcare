<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Order extends Model
{
    use HasFactory;

    protected $fillable = [
        'code', 'user_id', 'service_id', 'scheduled_date', 'time_slot', 'petugas_pref',
        'address', 'notes', 'subtotal', 'total', 'status', 'payment_method', 'expires_at', 'paid_at',
        'on_the_way_at', 'completed_at',
    ];

    protected $casts = [
        'subtotal' => 'integer',
        'total' => 'integer',
        'scheduled_date' => 'date',
        'expires_at' => 'datetime',
        'paid_at' => 'datetime',
        'on_the_way_at' => 'datetime',
        'completed_at' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function service(): BelongsTo
    {
        return $this->belongsTo(Service::class);
    }

    public function orderAddons(): HasMany
    {
        return $this->hasMany(OrderAddon::class);
    }

    public function payment(): HasOne
    {
        return $this->hasOne(Payment::class);
    }

    public function review(): HasOne
    {
        return $this->hasOne(Review::class);
    }

    public function isWaitingPayment(): bool
    {
        return $this->status === 'menunggu_pembayaran';
    }

    public function isProcessed(): bool
    {
        return $this->status === 'diproses';
    }

    public function isInJourney(): bool
    {
        return $this->status === 'dalam_perjalanan';
    }

    public function isCompleted(): bool
    {
        return $this->status === 'selesai';
    }

    public function isCancelled(): bool
    {
        return $this->status === 'dibatalkan';
    }

    public function statusLabels(): array
    {
        return [
            'menunggu_pembayaran' => 'Menunggu Pembayaran',
            'diproses' => 'Diproses',
            'dalam_perjalanan' => 'Dalam Perjalanan',
            'selesai' => 'Selesai',
            'dibatalkan' => 'Dibatalkan',
        ];
    }
}