<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasManyThrough;

class Service extends Model
{
    use HasFactory;

    protected $fillable = [
        'slug', 'name', 'category', 'short_desc', 'detail_desc', 'price', 'unit', 'image',
    ];

    protected $casts = [
        'price' => 'integer',
    ];

    public function category(): string
    {
        return $this->category;
    }

    public function isCleaning(): bool
    {
        return $this->category === 'cleaning';
    }

    public function isLaundry(): bool
    {
        return $this->category === 'laundry';
    }

    public function inclusions(): HasMany
    {
        return $this->hasMany(ServiceInclusion::class)->orderBy('sort');
    }

    public function addons(): HasMany
    {
        return $this->hasMany(Addon::class);
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class);
    }
}