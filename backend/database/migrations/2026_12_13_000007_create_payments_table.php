<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_id')->constrained()->onDelete('cascade');
            $table->enum('method', ['qris', 'va']);
            $table->unsignedInteger('amount');
            $table->string('va_number')->nullable();
            $table->text('qr_payload')->nullable();
            $table->enum('status', ['pending', 'paid', 'expired'])->default('pending');
            $table->datetime('expires_at');
            $table->datetime('paid_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payments');
    }
};