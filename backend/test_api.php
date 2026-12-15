<?php
require_once __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);

// Test: POST /api/auth/login with proper JSON
$response2 = $kernel->handle(
    Illuminate\Http\Request::create('/api/auth/login', 'POST')->headers->set('Content-Type', 'application/json'),
    Illuminate\Http\Handlers\SendResponseToRegisteredHandler::class,
    2
);
// Use the put method to set json body properly
$req2 = Illuminate\Http\Request::create('/api/auth/login', 'POST');
$req2->headers->set('Content-Type', 'application/json');
$req2->replace(['email' => 'admin@test.com', 'password' => 'password']);
$response2 = $kernel->handle($req2, Illuminate\Http\Handlers\SendResponseToRegisteredHandler::class, 2);
echo "Test - POST /api/auth/login:\n";
echo "Status: " . $response2->getStatusCode() . "\n";
$body2 = $response2->getContent();
echo "Body: " . $body2 . "\n\n";