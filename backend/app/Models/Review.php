<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Review extends Model
{
    protected $fillable = [
        'go_group_id',
        'user_id',
        'rating',
        'comment',
    ];

    public function goGroup()
    {
        return $this->belongsTo(GoGroup::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}