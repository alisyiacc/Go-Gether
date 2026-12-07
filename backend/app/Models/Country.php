<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Country extends Model
{
    protected $fillable = ['name', 'code'];

    public function goGroups()
    {
        return $this->hasMany(GoGroup::class);
    }
}