<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GoGroup extends Model
{
    protected $fillable = [
        'seller_id', 'country_id', 'category_id',
        'name', 'initials', 'avatar_color', 'description',
        'rating', 'reviews_count',
    ];

    public function seller()
    {
        return $this->belongsTo(User::class, 'seller_id');
    }

    public function country()
    {
        return $this->belongsTo(Country::class);
    }

    public function category()
    {
        return $this->belongsTo(Category::class);
    }

    public function members()
    {
        return $this->belongsToMany(User::class, 'go_group_members')->withTimestamps();
    }

    public function messages()
    {
        return $this->hasMany(Message::class);
    }
}