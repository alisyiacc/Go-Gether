<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GoGroupPhoto extends Model
{
    protected $fillable = ['go_group_id', 'photo_path', 'caption'];

    protected $appends = ['photo_url'];

    public function getPhotoUrlAttribute()
    {
        return asset('storage/' . $this->photo_path);
    }

    public function goGroup()
    {
        return $this->belongsTo(GoGroup::class);
    }
}