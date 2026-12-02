<?php

use App\Http\Controllers\AuthController;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::middleware('throttle:10,1')->group(function () {
    Route::post('register', [AuthController::class, 'register']);
    Route::post('login', [AuthController::class, 'login']);
});

Route::middleware('auth:sanctum')->group(function () {
    Route::get('me', fn (Request $request) => $request->user());
    Route::post('logout', [AuthController::class, 'logout']);
    Route::get('workspace', fn () => ['station' => 'Nyamira Law Courts'])
        ->middleware('can:access-register');

    Route::middleware('can:manage-officers')->group(function () {
        Route::get('officers/pending', fn () => User::where('role', User::OFFICER)
            ->whereNull('approved_at')->orderBy('id')->limit(50)->get());
        Route::post('officers/{officer}/approve', function (User $officer) {
            abort_unless($officer->role === User::OFFICER, 404);
            User::whereKey($officer->id)->whereNull('approved_at')->update(['approved_at' => now()]);
            return response()->noContent();
        });
    });
});

Route::middleware(['auth:sanctum','can:access-register'])
    ->controller(\App\Http\Controllers\RegistryController::class)->group(function () {
        Route::get('registry', 'index');
        Route::post('files', 'store')->middleware('can:manage-officers');
        Route::post('files/{file}/requests', 'requestFile');
        Route::post('requests/{id}/decision', 'decide')->middleware('can:manage-officers');
        Route::post('files/{file}/handovers', 'start');
        Route::post('handovers/{id}/resolve', 'resolve');
    });
