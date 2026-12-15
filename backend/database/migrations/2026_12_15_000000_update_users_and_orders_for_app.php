<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // 1) Kolom alamat untuk profil pengguna.
        if (! Schema::hasColumn('users', 'address')) {
            Schema::table('users', function (Blueprint $table) {
                $table->text('address')->nullable()->after('password');
            });
        }

        // 2) Tabel orders dibuat ulang agar cocok dengan data yang dikirim aplikasi Flutter
        //    (layanan, add-on, total, alamat, kode pesanan, ulasan).
        //    Tabel lama belum pernah berhasil menyimpan pesanan, jadi aman dihapus.
        Schema::dropIfExists('orders');

        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('code', 40);
            $table->json('service_snapshot');
            $table->json('addons')->nullable();
            $table->date('schedule_date');
            $table->string('schedule_time_slot', 50);
            $table->string('petugas_pref', 20)->default('Bebas');
            $table->text('address')->nullable();
            $table->text('notes')->nullable();
            $table->unsignedInteger('total')->default(0);
            $table->string('payment_method', 20)->default('qris');
            $table->string('va_number', 50)->nullable();
            $table->string('status', 30)->default('menungguPembayaran');
            $table->unsignedTinyInteger('service_rating')->nullable();
            $table->unsignedTinyInteger('petugas_rating')->nullable();
            $table->text('review')->nullable();
            $table->timestamps();

            $table->unique(['user_id', 'code']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('orders');

        if (Schema::hasColumn('users', 'address')) {
            Schema::table('users', function (Blueprint $table) {
                $table->dropColumn('address');
            });
        }
    }
};