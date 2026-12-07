<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('seller_applications', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('full_name');
            $table->string('nik', 20);
            $table->string('ktp_path'); // Path file di disk privat (storage/app/private/...)
            $table->enum('status', ['pending', 'approved', 'rejected'])->default('approved'); // Langsung approved agar langsung bisa dites buat GO
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('seller_applications');
    }
};