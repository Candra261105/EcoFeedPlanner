<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class FeedFormula extends Model
{
    protected $fillable = ['user_id', 'formula_name', 'ingredients', 'total_cost_per_kg'];

    protected $casts = ['ingredients' => 'array'];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
