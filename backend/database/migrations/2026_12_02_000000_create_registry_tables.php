<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('case_files', function (Blueprint $t) {
            $t->id();
            $t->uuid('label')->unique();
            foreach (['station','court','division','category','number'] as $key) $t->string($key, 64);
            $t->unsignedSmallInteger('year');
            $t->string('shelf');
            $t->string('location');
            $t->foreignId('holder')->nullable()->constrained('users');
            $t->foreignId('registered_by')->constrained('users');
            $t->date('due')->nullable();
            $t->timestamps();
            $t->unique(['station','court','division','category','number','year'], 'case_identity');
        });
        Schema::create('file_requests', function (Blueprint $t) {
            $t->id();
            $t->foreignId('file_id')->constrained('case_files');
            $t->foreignId('officer')->constrained('users');
            $t->string('reason');
            $t->string('status')->default('Submitted');
            $t->string('decision_reason')->nullable();
            $t->foreignId('decided_by')->nullable()->constrained('users');
            $t->timestamps();
        });
        Schema::create('handovers', function (Blueprint $t) {
            $t->id();
            $t->foreignId('file_id')->constrained('case_files');
            $t->foreignId('request_id')->nullable()->constrained('file_requests');
            $t->foreignId('sender')->constrained('users');
            $t->foreignId('recipient')->constrained('users');
            $t->string('kind');
            $t->string('reason');
            $t->string('destination');
            $t->date('due')->nullable();
            $t->string('status')->default('Pending');
            $t->string('resolution')->nullable();
            $t->timestamps();
        });
    }
    public function down(): void
    {
        Schema::dropIfExists('handovers');
        Schema::dropIfExists('file_requests');
        Schema::dropIfExists('case_files');
    }
};
