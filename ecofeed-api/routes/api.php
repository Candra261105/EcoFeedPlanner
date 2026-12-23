<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\FeedFormulaController;
use App\Http\Controllers\FeedIngredientController;
use App\Http\Controllers\FeedSimulationController;
use App\Http\Controllers\GrowthLogController;
use App\Http\Controllers\PondController;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');

Route::middleware(['auth:sanctum', 'throttle:120,1'])->group(function () {
    Route::get('/user', [AuthController::class, 'user']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::apiResource('ponds', PondController::class);
    Route::apiResource('feed-ingredients', FeedIngredientController::class);
    Route::apiResource('feed-formulas', FeedFormulaController::class)->only(['index', 'store', 'destroy']);
    Route::apiResource('feed-simulations', FeedSimulationController::class)->only(['index', 'store']);

    Route::get('ponds/{pond}/growth-logs', [GrowthLogController::class, 'index']);
    Route::post('growth-logs', [GrowthLogController::class, 'store']);
    Route::delete('growth-logs/{growthLog}', [GrowthLogController::class, 'destroy']);
});
