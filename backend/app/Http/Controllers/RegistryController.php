<?php
namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Database\UniqueConstraintViolationException;

class RegistryController
{
    public function index(Request $r)
    {
        $user = $r->user();
        return DB::transaction(function () use ($user) {
            $requests = DB::table('file_requests')->latest('id');
            if ($user->role !== User::MANAGER) $requests->where('officer', $user->id);
            return [
                'files' => DB::table('case_files')->latest('id')->get(),
                'requests' => $requests->get(),
                'handovers' => DB::table('handovers')->latest('id')->get(),
                'people' => DB::table('users')->whereNotNull('approved_at')->orderBy('name')->get(['id','name','role']),
            ];
        });
    }

    public function store(Request $r)
    {
        $fields = $r->validate([
            'court'=>'required|string|max:64','division'=>'required|string|max:64',
            'category'=>'required|string|max:64','number'=>'required|string|max:64',
            'year'=>'required|integer|between:1900,2100','shelf'=>'required|string|max:255',
        ]);
        try {
            $id = DB::table('case_files')->insertGetId($fields + [
                'station'=>'Nyamira Law Courts','label'=>(string) Str::uuid(),
                'location'=>$fields['shelf'],'registered_by'=>$r->user()->id,
                'created_at'=>now(),'updated_at'=>now(),
            ]);
        } catch (UniqueConstraintViolationException $e) { abort(409, 'This case is already registered.'); }
        return response()->json(['id'=>$id], 201);
    }

    private function lockFile(int $id)
    {
        return DB::table('case_files')->where('id',$id)->lockForUpdate()->first() ?? abort(404);
    }

    private function requireAvailable(int $id): void
    {
        abort_if(DB::table('handovers')->where('file_id',$id)->where('status','Pending')->exists(),
            409,'This file already has a pending handover.');
    }

    public function requestFile(Request $r, int $file)
    {
        $r->validate(['reason'=>'required|string|max:255']);
        $user = $r->user();
        abort_unless($user->role === User::OFFICER,403);
        return DB::transaction(function () use ($r,$file,$user) {
            $row = $this->lockFile($file);
            $this->requireAvailable($file);
            abort_if($row->holder !== null,409,'This file is already issued.');
            $requests = DB::table('file_requests');
            abort_if((clone $requests)->where('file_id',$file)->where('officer',$user->id)
                ->whereIn('status',['Submitted','Approved'])->exists(),409,'You already requested this file.');
            $requests->insert(['file_id'=>$file,'officer'=>$user->id,'reason'=>$r->reason,
                'created_at'=>now(),'updated_at'=>now()]);
            return response()->noContent();
        });
    }

    public function decide(Request $r, int $id)
    {
        $r->validate(['status'=>'required|in:Approved,Declined','reason'=>'required_if:status,Declined|nullable|string|max:255']);
        $changed = DB::table('file_requests')->where('id',$id)->where('status','Submitted')
            ->update(['status'=>$r->status,'decision_reason'=>$r->reason,'decided_by'=>$r->user()->id,'updated_at'=>now()]);
        abort_unless($changed,409,'This request is no longer open.');
        return response()->noContent();
    }

    public function start(Request $r, int $file)
    {
        $r->validate(['kind'=>'required|in:Issue,Transfer,Return','recipient'=>'required|integer',
            'destination'=>'required_unless:kind,Return|nullable|string|max:255','reason'=>'required|string|max:255',
            'due'=>'nullable|date_format:Y-m-d']);
        return DB::transaction(function () use ($r,$file) {
            $f = $this->lockFile($file);
            $this->requireAvailable($file);
            $user = $r->user();
            $to = User::whereNotNull('approved_at')->findOrFail($r->recipient);
            abort_if($to->id === $user->id,422,'Choose another recipient.');
            $requestId = null;
            if ($r->kind === 'Issue') {
                abort_unless($user->role === User::MANAGER && $f->holder === null,403);
                $requestId = DB::table('file_requests')->where('file_id',$file)->where('officer',$to->id)
                    ->where('status','Approved')->value('id');
                abort_unless($requestId,409,'An approved request is required.');
            } else {
                abort_unless($user->role === User::OFFICER && (int)$f->holder === $user->id,403);
            }
            abort_unless($to->role === ($r->kind === 'Return' ? User::MANAGER : User::OFFICER),422,'Invalid recipient role.');
            DB::table('handovers')->insert(['file_id'=>$file,'request_id'=>$requestId,'kind'=>$r->kind,
                'sender'=>$user->id,'recipient'=>$to->id,'destination'=>$r->kind === 'Return' ? $f->shelf : $r->destination,
                'reason'=>$r->reason,'due'=>$r->kind === 'Issue' ? $r->due : null,'created_at'=>now(),'updated_at'=>now()]);
            return response()->noContent();
        });
    }

    public function resolve(Request $r, int $id)
    {
        $r->validate(['status'=>'required|in:Confirmed,Rejected,Cancelled','reason'=>'required_unless:status,Confirmed|nullable|string|max:255',
            'shelf'=>'nullable|string|max:255']);
        return DB::transaction(function () use ($r,$id) {
            $fileId = DB::table('handovers')->where('id',$id)->value('file_id') ?? abort(404);
            $f = $this->lockFile($fileId);
            $h = DB::table('handovers')->where('id',$id)->lockForUpdate()->first();
            abort_unless($h->status === 'Pending',409,'This handover has been resolved.');
            $actor = $r->status === 'Cancelled' ? $h->sender : $h->recipient;
            abort_unless((int)$actor === $r->user()->id,403);
            $resolution = $r->reason;
            if ($r->status === 'Confirmed') {
                $return = $h->kind === 'Return';
                if ($return) $r->validate(['shelf'=>'required|string|max:255']);
                $location = $return ? $r->shelf : $h->destination;
                DB::table('case_files')->where('id',$fileId)->update([
                    'holder'=>$return ? null : $h->recipient,'location'=>$location,
                    'shelf'=>$return ? $location : $f->shelf,
                    'due'=>$return ? null : ($h->kind === 'Issue' ? $h->due : $f->due),'updated_at'=>now(),
                ]);
                $resolution = $location;
                if ($h->request_id) DB::table('file_requests')->where('id',$h->request_id)->update(['status'=>'Issued','updated_at'=>now()]);
            }
            DB::table('handovers')->where('id',$id)->update(['status'=>$r->status,'resolution'=>$resolution,'updated_at'=>now()]);
            return response()->noContent();
        });
    }
}
