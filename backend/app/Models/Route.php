<?php

namespace App\Models;

use Database\Factories\RouteFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Route extends Model
{
    /** @use HasFactory<RouteFactory> */
    use HasFactory;

    protected $fillable = [
        'route_code',
        'route_name',
        'origin_name',
        'destination_name',
        'estimated_duration_minutes',
        'route_status',
    ];

    public function stops(): BelongsToMany
    {
        return $this->belongsToMany(Stop::class, 'route_stops')
            ->withPivot(['stop_order', 'distance_from_origin_km'])
            ->withTimestamps()
            ->orderByPivot('stop_order');
    }

    public function fareRules(): HasMany
    {
        return $this->hasMany(FareRule::class);
    }
}
