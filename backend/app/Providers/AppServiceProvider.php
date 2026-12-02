<?php
namespace App\Providers;

use App\Models\User;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function boot(): void
    {
        Gate::define('manage-officers', fn (User $user) =>
            $user->role === User::MANAGER && $user->approved_at !== null);
        Gate::define('access-register', fn (User $user) => $user->approved_at !== null);
    }
}
