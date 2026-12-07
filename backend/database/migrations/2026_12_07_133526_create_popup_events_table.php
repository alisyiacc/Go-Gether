<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('popup_events', function (Blueprint $table) {
            $table->id();
            $table->foreignId('country_id')->constrained('countries')->cascadeOnDelete();
            $table->string('city'); // TOKYO, OSAKA, SEOUL, BANGKOK
            $table->string('category'); // POP-UP STORE, ONE PIECE COLLECTION, dll
            $table->string('title'); // JJK Hidden Inventory, Mugiwara Store, dll
            $table->string('date_label'); // 12–28 Juni 2026 atau Coming soon
            $table->string('chip_color')->default('#D9F99D');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('popup_events');
    }
};