<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('feed_simulations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('pond_id')->constrained()->cascadeOnDelete();
            $table->string('pond_name');
            $table->integer('formula_id');
            $table->string('formula_name');
            $table->decimal('daily_feed_kg', 10, 2);
            $table->decimal('factory_feed_price', 10, 2);
            $table->decimal('alternative_feed_price', 10, 2);
            $table->decimal('daily_saving', 10, 2);
            $table->decimal('monthly_saving', 10, 2);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('feed_simulations');
    }
};
