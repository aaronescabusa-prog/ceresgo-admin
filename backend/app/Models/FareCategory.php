<?php

namespace App\Models;

use Database\Factories\FareCategoryFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class FareCategory extends Model
{
    /** @use HasFactory<FareCategoryFactory> */
    use HasFactory;

    protected $fillable = ['category_name', 'description'];

    public function fareRules(): HasMany
    {
        return $this->hasMany(FareRule::class);
    }
}
