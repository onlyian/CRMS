<?php

use App\Models\User;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;

Artisan::command('rms:create-manager', function () {
    $name = trim((string) $this->ask('Manager name'));
    $email = Str::lower(trim((string) $this->ask('Manager work email')));
    $password = $this->secret('Manager password (8 or more characters)');
    $validator = Validator::make(compact('name', 'email', 'password'), [
        'name' => 'required|string|max:255',
        'email' => 'required|email|max:255|unique:users,email',
        'password' => 'required|string|min:8|max:72',
    ]);
    if ($validator->fails() || strlen((string) $password) > 72) {
        $this->error($validator->errors()->first() ?: 'Password exceeds 72 bytes.');
        return 1;
    }
    $manager = new User(compact('name', 'email', 'password'));
    $manager->role = User::MANAGER;
    $manager->approved_at = now();
    $manager->save();
    $this->info('Records Manager created.');
    return 0;
});
