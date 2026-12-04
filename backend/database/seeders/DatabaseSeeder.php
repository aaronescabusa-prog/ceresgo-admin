<?php

namespace Database\Seeders;

use App\Models\FareCategory;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        foreach (['regular', 'student', 'senior_citizen', 'pwd'] as $categoryName) {
            FareCategory::query()->firstOrCreate(
                ['category_name' => $categoryName],
                ['description' => 'Category reference only; eligibility and fare rules require authorized validation.'],
            );
        }
    }
}
