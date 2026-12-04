<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RouteResource extends JsonResource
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
            'route_code' => $this->route_code,
            'route_name' => $this->route_name,
            'origin_name' => $this->origin_name,
            'destination_name' => $this->destination_name,
            'estimated_duration_minutes' => $this->estimated_duration_minutes,
            'stops' => StopResource::collection($this->whenLoaded('stops')),
        ];
    }
}
