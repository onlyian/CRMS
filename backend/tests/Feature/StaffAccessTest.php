<?php
namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\TestCase;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;

class StaffAccessTest extends TestCase
{
    use RefreshDatabase;

    private array $input = [
        'name' => 'Test Officer', 'email' => 'officer@example.test',
        'password' => 'Example-123', 'password_confirmation' => 'Example-123',
    ];

    private function bearer(string $token): array
    {
        Auth::forgetGuards();
        return ['Authorization' => 'Bearer '.$token];
    }

    public function test_officer_signup_approval_login_and_logout(): void
    {
        $created = $this->postJson('/api/register', $this->input)->assertCreated()
            ->assertJsonPath('user.role', 'registry_officer')->assertJsonPath('user.approved_at', null);
        $id = $created->json('user.id');
        $token = $created->json('token');
        $this->assertTrue(Hash::check($this->input['password'], User::findOrFail($id)->password));
        $this->getJson('/api/me', $this->bearer($token))->assertOk();
        $this->getJson('/api/workspace', $this->bearer($token))->assertForbidden();
        $this->postJson("/api/officers/$id/approve", [], $this->bearer($token))->assertForbidden();
        $manager = new User(['name' => 'Test Manager', 'email' => 'manager@example.test', 'password' => 'Example-456']);
        $manager->role = User::MANAGER;
        $manager->approved_at = now();
        $manager->save();
        $managerToken = $this->postJson('/api/login', [
            'email' => $manager->email, 'password' => 'Example-456',
        ])->assertOk()->json('token');
        $this->getJson('/api/officers/pending', $this->bearer($managerToken))->assertJsonPath('0.id', $id);
        $this->postJson("/api/officers/$id/approve", [], $this->bearer($managerToken))->assertNoContent();
        $this->getJson('/api/workspace', $this->bearer($token))->assertOk();
        $this->getJson('/api/officers/pending', $this->bearer($token))->assertForbidden();
        $this->postJson('/api/logout', [], $this->bearer($token))->assertNoContent();
        $this->getJson('/api/me', $this->bearer($token))->assertUnauthorized();
        $this->postJson('/api/login', $this->input)->assertOk()->assertJsonPath('user.id', $id);
    }

    public function test_invalid_credentials_duplicate_email_and_role_injection(): void
    {
        $this->postJson('/api/register', $this->input + ['role' => 'records_manager'])
            ->assertUnprocessable()->assertJsonValidationErrors('role');
        $this->postJson('/api/register', $this->input)->assertCreated();
        $this->postJson('/api/register', $this->input)->assertUnprocessable()->assertJsonValidationErrors('email');
        $this->postJson('/api/login', ['email' => $this->input['email'], 'password' => 'incorrect'])
            ->assertUnauthorized();
    }
}
