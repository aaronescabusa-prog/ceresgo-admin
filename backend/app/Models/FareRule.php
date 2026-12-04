<?php

namespace App\Models;

use Database\Factories\FareRuleFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FareRule extends Model
{
    /** @use HasFactory<FareRuleFactory> */
    use HasFactory;

    protected $fillable = [
        'route_id',
        'origin_stop_id',
        'destination_stop_id',
        'fare_category_id',
        'base_fare',
        'discount_amount',
        'final_fare',
        'effective_from',
        'effective_until',
        'approval_status',
        'approved_by',
        'approved_at',
    ];

    protected function casts(): array
    {
        return [
            'base_fare' => 'decimal:2',
            'discount_amount' => 'decimal:2',
            'final_fare' => 'decimal:2',
            'effective_from' => 'date',
            'effective_until' => 'date',
            'approved_at' => 'datetime',
        ];
    }

    public function route(): BelongsTo
    {
        return $this->belongsTo(Route::class);
    }

    public function originStop(): BelongsTo
    {
        return $this->belongsTo(Stop::class, 'origin_stop_id');
    }

    public function destinationStop(): BelongsTo
    {
        return $this->belongsTo(Stop::class, 'destination_stop_id');
    }

    public function fareCategory(): BelongsTo
    {
        return $this->belongsTo(FareCategory::class);
    }
}
