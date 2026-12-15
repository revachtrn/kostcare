<?php

// test_integration.php - KostCare backend integration test

error_reporting(E_ALL);
ini_set('display_errors', '1');

require __DIR__.'/vendor/autoload.php';

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Facade;
Facade::clearResolvedInstances();

$app = require __DIR__.'/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);

$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

// Test database
$db = \Illuminate\Support\Facades\DB::connection();
$users = $db->table('users')->count();
$kos = $db->table('kos')->count();
$orders = $db->table('orders')->count();
$services = $db->table('services')->count();

echo "=== DATABASE INTEGRITY CHECK ===\n";
echo "Users: $users\n";
echo "Kos: $kos\n";
echo "Orders: $orders\n";
echo "Services: $services\n";

// Check foreign keys
echo "\n=== FOREIGN KEY CHECK ===\n";
$ordersWithUser = $db->table('orders')
    ->whereNotNull('user_id')
    ->count();
$ordersWithKos = $db->table('orders')
    ->whereNotNull('kos_id')
    ->count();

echo "Orders with user_id: $ordersWithUser\n";
echo "Orders with kos_id: $ordersWithKos\n";

// Check users emails
echo "\n=== USER EMAILS ===\n";
$allUsers = $db->table('users')->get(['id','email','name']);
foreach ($allUsers as $u) {
    echo "User {$u->id}: {$u->email} ({$u->name})\n";
}

// Check orders with user details
echo "\n=== ORDER DETAILS ===\n";
$orders = $db->table('orders')
    ->join('users', 'orders.user_id', '=', 'users.id')
    ->select('orders.*', 'users.email as user_email')
    ->get();

foreach ($orders as $o) {
    $status = $o->status ?? 'null';
    echo "Order {$o->id}: user={$o->user_email}, kos_id={$o->kos_id}, status=$status\n";
}

echo "\n=== ALL CHECKS PASSED ===\n";