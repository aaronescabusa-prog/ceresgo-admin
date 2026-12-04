<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\FareMatrixResource;
use App\Models\FareCategory;
use App\Models\FareRule;
use App\Models\Route;
use Illuminate\Http\Request;

class FareMatrixController extends Controller
{
    public function show(Request $request, string $route): FareMatrixResource
    {
        $validated = $request->validate([
            'category' => ['sometimes', 'string', 'max:80'],
            'effective_on' => ['sometimes', 'date_format:Y-m-d'],
        ]);

        $routeRecord = Route::query()
            ->where('route_status', 'active')
            ->with('stops')
            ->findOrFail($route);
        $categoryName = $validated['category'] ?? 'regular';
        $category = FareCategory::query()->where('category_name', $categoryName)->firstOrFail();
        $effectiveOn = $validated['effective_on'] ?? now()->toDateString();
        $stops = $routeRecord->stops;
        $stopIds = $stops->modelKeys();

        $rules = FareRule::query()
            ->where('route_id', $routeRecord->id)
            ->where('fare_category_id', $category->id)
            ->where('approval_status', 'approved')
            ->whereDate('effective_from', '<=', $effectiveOn)
            ->where(function ($query) use ($effectiveOn): void {
                $query->whereNull('effective_until')->orWhereDate('effective_until', '>=', $effectiveOn);
            })
            ->whereIn('origin_stop_id', $stopIds)
            ->whereIn('destination_stop_id', $stopIds)
            ->orderByDesc('effective_from')
            ->get()
            ->unique(fn (FareRule $rule): string => $rule->origin_stop_id.':'.$rule->destination_stop_id)
            ->keyBy(fn (FareRule $rule): string => $rule->origin_stop_id.':'.$rule->destination_stop_id);

        $rows = $stops->values()->map(function ($origin, int $originIndex) use ($stops, $rules): array {
            $cells = $stops->values()->map(function ($destination, int $destinationIndex) use ($origin, $originIndex, $rules): array {
                if ($destinationIndex <= $originIndex) {
                    return ['destination_stop_id' => $destination->id, 'destination' => $destination->stop_name, 'available' => false, 'fare' => null];
                }

                $rule = $rules->get($origin->id.':'.$destination->id);

                return [
                    'destination_stop_id' => $destination->id,
                    'destination' => $destination->stop_name,
                    'available' => $rule !== null,
                    'fare' => $rule?->final_fare,
                    'fare_rule_id' => $rule?->id,
                ];
            });

            return [
                'origin_stop_id' => $origin->id,
                'origin' => $origin->stop_name,
                'cells' => $cells,
            ];
        });

        return new FareMatrixResource([
            'route' => ['id' => $routeRecord->id, 'code' => $routeRecord->route_code, 'name' => $routeRecord->route_name],
            'category' => $category->category_name,
            'effective_on' => $effectiveOn,
            'stops' => $stops->map(fn ($stop): array => ['id' => $stop->id, 'name' => $stop->stop_name])->values(),
            'rows' => $rows,
        ]);
    }
}
