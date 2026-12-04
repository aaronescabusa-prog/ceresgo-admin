<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class FareMatrixResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'route' => $this->resource['route'],
            'category' => $this->resource['category'],
            'effective_on' => $this->resource['effective_on'],
            'stops' => $this->resource['stops'],
            'rows' => $this->resource['rows'],
            'data_notice' => 'Fare values require validation against an authorized, approved source before operational use.',
        ];
    }
}
