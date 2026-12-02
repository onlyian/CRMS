<?php
namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens;

    public const MANAGER = 'records_manager';
    public const OFFICER = 'registry_officer';
    protected $fillable = ['name', 'email', 'password'];
    protected $visible = ['id', 'name', 'email', 'role', 'approved_at'];

    protected function casts(): array
    {
        return ['password' => 'hashed', 'approved_at' => 'datetime'];
    }
}
