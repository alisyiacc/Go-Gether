<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SellerApplication extends Model
{
    protected $fillable = [
        'user_id',
        'full_name',
        'nik',
        'ktp_path',
        'status',
    ];

    protected $hidden = [
        'ktp_path', // Sembunyikan path file privat dari respons JSON umum
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}