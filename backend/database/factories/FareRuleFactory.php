<?php

namespace Database\Factories;

use App\Models\FareCategory;
use App\Models\FareRule;
use App\Models\Route;
use App\Models\Stop;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<FareRule>
 */
class FareRuleFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        $route = Route::factory()->create();
        $origin = Stop::factory()->create();
        $destination = Stop::factory()->create();
        $route->stops()->attach($origin->id, ['stop_order' => 1]);
        $route->stops()->attach($destination->id, ['stop_order' => 2]);
        $baseFare = fake()->randomFloat(2, 1, 100);

        return [
            'route_id' => $route->id,
            'origin_stop_id' => $origin->id,
            'destination_stop_id' => $destination->id,
            'fare_category_id' => FareCategory::factory(),
            'base_fare' => $baseFare,
            'discount_amount' => 0,
            'final_fare' => $baseFare,
            'effective_from' => now()->toDateString(),
            'effective_until' => null,
            'approval_status' => 'draft',
            'approved_by' => null,
            'approved_at' => null,
        ];
    }
}
