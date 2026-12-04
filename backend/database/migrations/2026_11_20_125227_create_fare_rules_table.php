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
        Schema::create('fare_rules', function (Blueprint $table) {
            $table->id();
            $table->foreignId('route_id')->constrained()->restrictOnDelete();
            $table->foreignId('origin_stop_id')->constrained('stops')->restrictOnDelete();
            $table->foreignId('destination_stop_id')->constrained('stops')->restrictOnDelete();
            $table->foreignId('fare_category_id')->constrained()->restrictOnDelete();
            $table->decimal('base_fare', 10, 2);
            $table->decimal('discount_amount', 10, 2)->default(0);
            $table->decimal('final_fare', 10, 2);
            $table->date('effective_from');
            $table->date('effective_until')->nullable();
            $table->string('approval_status', 20)->default('draft')->index();
            $table->foreignId('approved_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('approved_at')->nullable();
            $table->index(['route_id', 'origin_stop_id', 'destination_stop_id', 'fare_category_id', 'approval_status'], 'fare_rule_lookup_index');
            $table->index(['effective_from', 'effective_until'], 'fare_rule_effective_dates_index');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('fare_rules');
    }
};
