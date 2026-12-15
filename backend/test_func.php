<?php
error_reporting(E_ALL);
ini_set('display_errors', '1');

require __DIR__ . '/vendor/autoload.php';

$app = require __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

echo "=== KOSTCARE FUNCTIONAL TEST ===\n\n";

// DB connection
$db = \Illuminate\Support\Facades\DB::connection();

// Count tables
$users = $db->table('users')->count();
$kos = $db->table('kos')->count();
$services = $db->table('services')->count();
$orders = $db->table('orders')->count();

echo "Users: $users\n";
echo "Kos: $kos\n";
echo "Services: $services\n";
echo "Orders: $orders\n\n";

// Users emails
echo "=== USERS ===\n";
$allUsers = $db->table('users')->get(['id','email','name']);
foreach ($allUsers as $u) {
    echo "  User {$u->id}: {$u->email} ({$u->name})\n";
}

// Kos data
echo "\n=== KOS ===\n";
$allKos = $db->table('kos')->get();
foreach ($allKos as $k) {
    echo "  Kos ID {$k->id}: {$k->name}\n";
}

// Services data
echo "\n=== SERVICES ===\n";
$allServices = $db->table('services')->get();
foreach ($allServices as $s) {
    echo "  Service ID {$s->id}: {$s->name} - Rp" . number_format($s->price, 0) . "\n";
}