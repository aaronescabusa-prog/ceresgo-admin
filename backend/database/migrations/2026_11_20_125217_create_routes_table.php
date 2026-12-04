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
        Schema::create('routes', function (Blueprint $table) {
            $table->id();
            $table->string('route_code', 50)->unique();
            $table->string('route_name', 150);
            $table->string('origin_name', 150);
            $table->string('destination_name', 150);
            $table->unsignedInteger('estimated_duration_minutes')->nullable();
            $table->string('route_status', 20)->default('inactive')->index();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('routes');
    }
};
