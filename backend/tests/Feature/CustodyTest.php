<?php
namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\TestCase;
use Laravel\Sanctum\Sanctum;

class CustodyTest extends TestCase
{
    use RefreshDatabase;

    private function staff(string $name, string $role): User
    {
        $user = new User(['name'=>$name, 'email'=>$name.'@example.test', 'password'=>'test-password']);
        $user->role = $role;
        $user->approved_at = now();
        $user->save();
        return $user;
    }

    public function test_only_the_recipient_can_complete_a_handover_and_change_custody(): void
    {
        $manager = $this->staff('Manager', User::MANAGER);
        $officer = $this->staff('Officer', User::OFFICER);
        $next = $this->staff('Recipient', User::OFFICER);
        Sanctum::actingAs($manager);
        $id = $this->postJson('/api/files', ['court'=>'High Court','division'=>'Civil','category'=>'Appeal',
            'number'=>'DEMO-01','year'=>2026,'shelf'=>'A-3'])->assertCreated()->json('id');
        Sanctum::actingAs($officer);
        $this->postJson("/api/files/$id/requests", ['reason'=>'Review'])->assertNoContent();
        $request = $this->getJson('/api/registry')->json('requests.0.id');
        $this->postJson("/api/requests/$request/decision", ['status'=>'Approved'])->assertForbidden();
        Sanctum::actingAs($manager);
        $this->postJson("/api/requests/$request/decision", ['status'=>'Approved'])->assertNoContent();
        $issue = ['kind'=>'Issue','recipient'=>$officer->id,'destination'=>'Desk 4','reason'=>'Approved request'];
        $this->postJson("/api/files/$id/handovers", $issue)->assertNoContent();
        $this->postJson("/api/files/$id/handovers", $issue)->assertConflict();
        $this->assertDatabaseHas('case_files', ['id'=>$id,'holder'=>null,'location'=>'A-3']);
        $move = $this->getJson('/api/registry')->json('handovers.0.id');
        $this->postJson("/api/handovers/$move/resolve", ['status'=>'Confirmed'])->assertForbidden();
        Sanctum::actingAs($officer);
        $this->postJson("/api/handovers/$move/resolve", ['status'=>'Confirmed'])->assertNoContent();
        $this->postJson("/api/handovers/$move/resolve", ['status'=>'Confirmed'])->assertConflict();
        $this->assertDatabaseHas('case_files', ['id'=>$id,'holder'=>$officer->id,'location'=>'Desk 4']);
        $this->postJson("/api/files/$id/handovers", ['kind'=>'Transfer','recipient'=>$next->id,
            'destination'=>'Desk 8','reason'=>'Review'])->assertNoContent();
        $move = $this->getJson('/api/registry')->json('handovers.0.id');
        Sanctum::actingAs($next);
        $this->postJson("/api/handovers/$move/resolve", ['status'=>'Rejected','reason'=>'Folder not received'])->assertNoContent();
        $this->assertDatabaseHas('case_files', ['id'=>$id,'holder'=>$officer->id]);
        Sanctum::actingAs($officer);
        $this->postJson("/api/files/$id/handovers", ['kind'=>'Return','recipient'=>$manager->id,'reason'=>'Review complete'])->assertNoContent();
        $move = $this->getJson('/api/registry')->json('handovers.0.id');
        Sanctum::actingAs($manager);
        $this->postJson("/api/handovers/$move/resolve", ['status'=>'Confirmed','shelf'=>'B-1'])->assertNoContent();
        $this->assertDatabaseHas('case_files', ['id'=>$id,'holder'=>null,'location'=>'B-1']);
    }
}
