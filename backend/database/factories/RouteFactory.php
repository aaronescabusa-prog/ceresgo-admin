<?php

namespace Database\Factories;

use App\Models\Route;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Route>
 */
class RouteFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'route_code' => 'DEMO-'.fake()->unique()->numerify('####'),
            'route_name' => 'Demonstration route '.fake()->unique()->numerify('###'),
            'origin_name' => 'Demonstration origin',
            'destination_name' => 'Demonstration destination',
            'estimated_duration_minutes' => null,
            'route_status' => 'inactive',
        ];
    }
}
