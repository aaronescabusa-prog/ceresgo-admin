<?php

use App\Http\Controllers\Api\V1\FareMatrixController;
use App\Http\Controllers\Api\V1\FareRuleController;
use App\Http\Controllers\Api\V1\RouteController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function (): void {
    Route::get('routes', [RouteController::class, 'index'])->name('api.v1.routes.index');
    Route::get('routes/{route}', [RouteController::class, 'show'])->whereNumber('route')->name('api.v1.routes.show');
    Route::get('routes/{route}/fare-matrix', [FareMatrixController::class, 'show'])->whereNumber('route')->name('api.v1.routes.fare-matrix');
    Route::get('fare-rules', [FareRuleController::class, 'index'])->name('api.v1.fare-rules.index');
});
