<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class FeedIngredient extends Model
{
    protected $fillable = ['user_id', 'name', 'category', 'price_per_kg', 'source_type', 'source_name', 'availability', 'nutrition_note'];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
