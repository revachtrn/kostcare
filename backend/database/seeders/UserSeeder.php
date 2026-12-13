<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        // Demo account
        User::create([
            'name' => 'Pengguna Demo',
            'email' => 'demo@kostcare.test',
            'password' => bcrypt('password'),
            'role' => 'user',
            'email_verified_at' => now(),
        ]);

        // Example users from review_data.dart
        $exampleUsers = [
            ['name' => 'Fitria Nur', 'email' => 'fitria@kostcare.test'],
            ['name' => 'Muhammad F', 'email' => 'muhammadf@kostcare.test'],
            ['name' => 'Thytasnerra', 'email' => 'thytasnerra@kostcare.test'],
            ['name' => 'Rina A.', 'email' => 'rina@kostcare.test'],
            ['name' => 'Dimas P.', 'email' => 'dimasp@kostcare.test'],
            ['name' => 'Salsa M.', 'email' => 'salsa@kostcare.test'],
            ['name' => 'Bagus T.', 'email' => 'bagus@kostcare.test'],
            ['name' => 'Nadia R.', 'email' => 'nadia@kostcare.test'],
            ['name' => 'Ardi S.', 'email' => 'ardi@kostcare.test'],
        ];

        foreach ($exampleUsers as $userData) {
            User::create([
                'name' => $userData['name'],
                'email' => $userData['email'],
                'role' => 'user',
                'email_verified_at' => now(),
            ]);
        }
    }
}