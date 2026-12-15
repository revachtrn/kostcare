<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('kos', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->text('description')->nullable();
            $table->string('address');
            $table->string('city')->default('Jakarta');
            $table->string('image')->nullable();
            $table->decimal('price', 10, 2);
            $table->integer('capacity');
            $table->integer('current_residents')->default(0);
            $table->enum('gender', ['male', 'female', 'mixed'])->default('mixed');
            $table->string('facilities')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('kos');
    }
};