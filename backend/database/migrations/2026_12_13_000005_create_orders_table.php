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
            $table->string('code')->unique();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->foreignId('service_id')->constrained()->onDelete('cascade');
            $table->date('scheduled_date');
            $table->string('time_slot');
            $table->enum('petugas_pref', ['Perempuan', 'Laki-laki', 'Bebas']);
            $table->text('address');
            $table->text('notes')->nullable();
            $table->unsignedInteger('subtotal');
            $table->unsignedInteger('total');
            $table->enum('status', ['menunggu_pembayaran', 'diproses', 'dalam_perjalanan', 'selesai', 'dibatalkan'])->default('menunggu_pembayaran');
            $table->enum('payment_method', ['qris', 'va'])->nullable();
            $table->datetime('expires_at')->nullable();
            $table->datetime('paid_at')->nullable();
            $table->datetime('on_the_way_at')->nullable();
            $table->datetime('completed_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};