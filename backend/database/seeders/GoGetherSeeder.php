<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Country;
use App\Models\GoGroup;
use App\Models\PopupEvent;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class GoGetherSeeder extends Seeder
{
    public function run(): void
    {
        // Negara
        $jp = Country::firstOrCreate(['name' => 'Jepang'], ['code' => 'JP']);
        $kr = Country::firstOrCreate(['name' => 'Korea'], ['code' => 'KR']);
        $th = Country::firstOrCreate(['name' => 'Thailand'], ['code' => 'TH']);

        // Kategori
        $anime = Category::firstOrCreate(['name' => 'Anime']);
        $manhwa = Category::firstOrCreate(['name' => 'Manhwa']);
        $lakorn = Category::firstOrCreate(['name' => 'Lakorn']);

        // Seller
        $nadine = User::firstOrCreate(['email' => 'nadine@gogether.id'], [
            'name' => 'Nadine P.',
            'password' => Hash::make('password123'),
        ]);
        $jiwon = User::firstOrCreate(['email' => 'jiwon@gogether.id'], [
            'name' => 'Jiwon K.',
            'password' => Hash::make('password123'),
        ]);
        $ploy = User::firstOrCreate(['email' => 'ploy@gogether.id'], [
            'name' => 'Ploy S.',
            'password' => Hash::make('password123'),
        ]);

        // Grup GO
        GoGroup::firstOrCreate(['name' => 'MochiGO Japan'], [
            'seller_id' => $nadine->id,
            'country_id' => $jp->id,
            'category_id' => $anime->id,
            'initials' => 'MP',
            'avatar_color' => '#D9F99D',
            'rating' => 4.9,
            'reviews_count' => 128,
        ]);

        GoGroup::firstOrCreate(['name' => 'Seoul Cart Club'], [
            'seller_id' => $jiwon->id,
            'country_id' => $kr->id,
            'category_id' => $manhwa->id,
            'initials' => 'AK',
            'avatar_color' => '#FDA4AF',
            'rating' => 4.8,
            'reviews_count' => 94,
        ]);

        GoGroup::firstOrCreate(['name' => 'Bangkok Buddy'], [
            'seller_id' => $ploy->id,
            'country_id' => $th->id,
            'category_id' => $lakorn->id,
            'initials' => 'MA',
            'avatar_color' => '#DDD6FE',
            'rating' => 4.9,
            'reviews_count' => 77,
        ]);

        // Agenda Pop-Up Events
        PopupEvent::firstOrCreate(['title' => 'JJK Hidden Inventory'], [
            'country_id' => $jp->id,
            'city' => 'TOKYO',
            'category' => 'POP-UP STORE',
            'date_label' => '12–28 Juni 2026',
            'chip_color' => '#D9F99D',
        ]);

        PopupEvent::firstOrCreate(['title' => 'Mugiwara Store'], [
            'country_id' => $jp->id,
            'city' => 'OSAKA',
            'category' => 'ONE PIECE COLLECTION',
            'date_label' => 'Coming soon',
            'chip_color' => '#FDA4AF',
        ]);

        PopupEvent::firstOrCreate(['title' => 'Webtoon Collectives'], [
            'country_id' => $kr->id,
            'city' => 'SEOUL',
            'category' => 'MERCH & EXHIBITION',
            'date_label' => '3–12 Juli 2026',
            'chip_color' => '#DDD6FE',
        ]);

        PopupEvent::firstOrCreate(['title' => 'Fandom Weekend'], [
            'country_id' => $th->id,
            'city' => 'BANGKOK',
            'category' => 'SPECIAL POP-UP',
            'date_label' => 'Coming soon',
            'chip_color' => '#D9F99D',
        ]);
    }
}