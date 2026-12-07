<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('go_group_members', function (Blueprint $table) {
            $table->id();
            $table->foreignId('go_group_id')->constrained('go_groups')->cascadeOnDelete();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->timestamps();

            $table->unique(['go_group_id', 'user_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('go_group_members');
    }
};