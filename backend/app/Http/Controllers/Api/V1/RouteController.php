<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\RouteResource;
use App\Models\Route;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class RouteController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $validated = $request->validate([
            'search' => ['sometimes', 'string', 'max:100'],
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
        ]);

        $routes = Route::query()
            ->where('route_status', 'active')
            ->with('stops')
            ->when($validated['search'] ?? null, function ($query, string $search): void {
                $query->where(function ($query) use ($search): void {
                    $query->where('route_name', 'like', "%{$search}%")
                        ->orWhere('route_code', 'like', "%{$search}%")
                        ->orWhere('origin_name', 'like', "%{$search}%")
                        ->orWhere('destination_name', 'like', "%{$search}%");
                });
            })
            ->orderBy('route_name')
            ->paginate($validated['per_page'] ?? 25)
            ->withQueryString();

        return RouteResource::collection($routes);
    }

    public function show(string $route): RouteResource
    {
        $routeRecord = Route::query()
            ->where('route_status', 'active')
            ->with('stops')
            ->findOrFail($route);

        return new RouteResource($routeRecord);
    }
}
