<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->foreignId('kos_id')->constrained('kos')->onDelete('cascade');
            $table->date('schedule_date');
            $table->string('schedule_time_slot');
            $table->enum('petugas_pref', ['Perempuan', 'Laki-laki', 'Bebas'])->nullable();
            $table->text('notes')->nullable();
            $table->string('va_number')->nullable();
            $table->enum('payment_method', ['qris', 'va'])->nullable();
            $table->enum('status', ['menungguPembayaran', 'diproses', 'dalamPerjalanan', 'selesai', 'dibatalkan'])->default('menungguPembayaran');
            $table->integer('service_rating')->nullable();
            $table->integer('petugas_rating')->nullable();
            $table->text('review')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};