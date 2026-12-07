<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PopupEvent extends Model
{
    protected $fillable = [
        'country_id',
        'city',
        'category',
        'title',
        'date_label',
        'chip_color',
    ];

    public function country()
    {
        return $this->belongsTo(Country::class);
    }
}