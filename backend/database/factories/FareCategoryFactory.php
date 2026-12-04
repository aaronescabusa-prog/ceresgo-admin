<?php

namespace Database\Factories;

use App\Models\FareCategory;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<FareCategory>
 */
class FareCategoryFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'category_name' => 'demo_'.fake()->unique()->slug(2),
            'description' => 'Synthetic factory record; not an approved fare category.',
        ];
    }
}
