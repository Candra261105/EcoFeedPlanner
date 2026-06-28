<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class FeedSimulation extends Model
{
    protected $fillable = ['user_id', 'pond_id', 'pond_name', 'formula_id', 'formula_name', 'daily_feed_kg', 'factory_feed_price', 'alternative_feed_price', 'daily_saving', 'monthly_saving'];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function pond()
    {
        return $this->belongsTo(Pond::class);
    }
}
