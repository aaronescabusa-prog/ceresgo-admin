<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class FareRuleResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'route_id' => $this->route_id,
            'route_name' => $this->whenLoaded('route', fn (): string => $this->route->route_name),
            'origin' => $this->whenLoaded('originStop', fn (): string => $this->originStop->stop_name),
            'destination' => $this->whenLoaded('destinationStop', fn (): string => $this->destinationStop->stop_name),
            'category' => $this->whenLoaded('fareCategory', fn (): string => $this->fareCategory->category_name),
            'base_fare' => $this->base_fare,
            'discount_amount' => $this->discount_amount,
            'final_fare' => $this->final_fare,
            'effective_from' => $this->effective_from?->toDateString(),
            'effective_until' => $this->effective_until?->toDateString(),
            'approval_status' => $this->approval_status,
        ];
    }
}
