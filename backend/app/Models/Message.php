<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Message extends Model
{
    protected $fillable = [
        'go_group_id',
        'user_id',
        'body',
        'image_path',
    ];

    protected $appends = ['image_url'];

    public function getImageUrlAttribute()
    {
        return $this->image_path ? asset('storage/' . $this->image_path) : null;
    }

    public function goGroup()
    {
        return $this->belongsTo(GoGroup::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}