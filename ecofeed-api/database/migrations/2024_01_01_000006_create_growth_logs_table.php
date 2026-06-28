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
        Schema::create('growth_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('pond_id')->constrained()->cascadeOnDelete();
            $table->string('pond_name');
            $table->integer('formula_id');
            $table->string('formula_name');
            $table->date('log_date');
            $table->decimal('average_weight', 8, 2);
            $table->integer('alive_fish_count');
            $table->decimal('total_feed_used', 10, 2);
            $table->decimal('biomass', 10, 2);
            $table->decimal('fcr', 8, 2)->nullable();
            $table->text('note')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('growth_logs');
    }
};
