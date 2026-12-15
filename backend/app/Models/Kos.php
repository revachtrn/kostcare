<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

#[Fillable(['name', 'address', 'city', 'price', 'capacity', 'current_residents', 'gender'])]
#[Hidden(['created_at', 'updated_at'])]
class Kos extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'description',
        'address',
        'city',
        'image',
        'price',
        'capacity',
        'current_residents',
        'gender',
        'facilities',
        'is_active',
    ];

    protected $casts = [
        'price' => 'decimal:2',
        'current_residents' => 'integer',
        'is_active' => 'boolean',
    ];

    public function orders()
    {
        return $this->hasMany(Order::class);
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }
}