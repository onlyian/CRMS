<?php
namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class AuthController
{
    public function register(Request $request)
    {
        $input = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255',
            'password' => 'required|string|min:8|max:72|confirmed',
            'role' => 'prohibited',
            'approved_at' => 'prohibited',
        ]);
        if (strlen($input['password']) > 72) {
            throw ValidationException::withMessages(['password' => 'Use a password of at most 72 bytes.']);
        }
        try {
            return DB::transaction(function () use ($input) {
                $input['email'] = Str::lower($input['email']);
                $user = User::create($input);
                return response()->json($this->session($user->refresh()), 201);
            });
        } catch (UniqueConstraintViolationException $e) {
            throw ValidationException::withMessages(['email' => 'This email address is already registered.']);
        }
    }

    public function login(Request $request)
    {
        $input = $request->validate(['email' => 'required|string|email|max:255', 'password' => 'required|string']);
        $user = User::where('email', Str::lower($input['email']))->first();
        if (!$user || !Hash::check($input['password'], $user->password)) {
            return response()->json(['message' => 'Email or password is incorrect.'], 401);
        }
        return response()->json($this->session($user));
    }

    private function session(User $user): array
    {
        $token = $user->createToken('flutter', ['*'], now()->addHours(12));
        return ['token' => $token->plainTextToken, 'user' => $user];
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();
        return response()->noContent();
    }
}
