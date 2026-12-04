<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class StopResource extends JsonResource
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
            'stop_name' => $this->stop_name,
            'municipality' => $this->municipality,
            'latitude' => $this->latitude,
            'longitude' => $this->longitude,
            'stop_order' => $this->whenPivotLoaded('route_stops', fn (): int => $this->pivot->stop_order),
            'distance_from_origin_km' => $this->whenPivotLoaded('route_stops', fn (): ?string => $this->pivot->distance_from_origin_km),
        ];
    }
}
