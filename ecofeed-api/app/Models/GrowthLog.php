<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GrowthLog extends Model
{
    protected $fillable = ['user_id', 'pond_id', 'pond_name', 'formula_id', 'formula_name', 'log_date', 'average_weight', 'alive_fish_count', 'total_feed_used', 'biomass', 'fcr', 'note'];

    protected $casts = ['log_date' => 'date'];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function pond()
    {
        return $this->belongsTo(Pond::class);
    }
}
