<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pond extends Model
{
    protected $fillable = ['user_id', 'pond_name', 'fish_type', 'fish_count', 'fish_age', 'average_weight', 'target_harvest_day', 'estimated_price_per_kg'];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function growthLogs()
    {
        return $this->hasMany(GrowthLog::class);
    }
}
