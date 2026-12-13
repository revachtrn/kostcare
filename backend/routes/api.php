<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ApiController;

Route::middleware('api')->group(['prefix' => 'v1'], function () {
    Route controller::get(ApiController::class, ['index']);
});

Route::middleware('auth:sanctum')->group(function () {
    Route controller::get(ApiController::class, ['me']);
});