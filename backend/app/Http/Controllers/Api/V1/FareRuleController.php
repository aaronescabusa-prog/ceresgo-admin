<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\FareRuleResource;
use App\Models\FareRule;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class FareRuleController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $validated = $request->validate([
            'route_id' => ['sometimes', 'integer', 'exists:routes,id'],
            'category' => ['sometimes', 'string', 'max:80'],
            'effective_on' => ['sometimes', 'date_format:Y-m-d'],
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
        ]);
        $effectiveOn = $validated['effective_on'] ?? now()->toDateString();

        $rules = FareRule::query()
            ->whereHas('route', fn ($query) => $query->where('route_status', 'active'))
            ->where('approval_status', 'approved')
            ->whereDate('effective_from', '<=', $effectiveOn)
            ->where(function ($query) use ($effectiveOn): void {
                $query->whereNull('effective_until')->orWhereDate('effective_until', '>=', $effectiveOn);
            })
            ->when($validated['route_id'] ?? null, fn ($query, int $routeId) => $query->where('route_id', $routeId))
            ->when($validated['category'] ?? null, fn ($query, string $category) => $query->whereHas('fareCategory', fn ($categoryQuery) => $categoryQuery->where('category_name', $category)))
            ->with(['route', 'originStop', 'destinationStop', 'fareCategory'])
            ->orderBy('route_id')
            ->orderBy('origin_stop_id')
            ->paginate($validated['per_page'] ?? 25)
            ->withQueryString();

        return FareRuleResource::collection($rules);
    }
}
