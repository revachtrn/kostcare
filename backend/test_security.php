<?php

require __DIR__ . '/vendor/autoload.php';

$app = require __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);

$results = [];

echo "=== SECURITY AUDIT TESTS ===\n\n";

// TEST 1: Email tidak terdaftar harus ditolak
echo "--- TEST 1: Register with non-existent email for login ---\n";
$request = Illuminate\Http\Request::create('http://localhost/api/auth/login', 'POST', [
    'email' => 'nonexistent@example.com',
    'password' => 'password123',
]);
$response = $kernel->handle($request);
$results['login_nonexistent_user'] = [
    'status' => $response->getStatusCode(),
    'success' => $response->getStatusCode() === 401,
];
echo "Status: " . $response->getStatusCode() . " - " . ($response->getStatusCode() === 401 ? "PASS" : "FAIL") . "\n";
$body = json_decode($response->getContent(), true);
echo "Body: " . json_encode($body) . "\n\n";

// TEST 2: Password salah harus ditolak
echo "--- TEST 2: Register then login with wrong password ---\n";
// First register a user
$request2 = Illuminate\Http\Request::create('http://localhost/api/auth/register', 'POST', [
    'name' => 'Security Test',
    'email' => 'security@example.com',
    'password' => 'password123',
    'password_confirmation' => 'password123',
]);
$response2 = $kernel->handle($request2);

$token = null;
if (preg_match('/"token":"([^"]+)"/', $response2->getContent(), $matches)) {
    $token = $matches[1];
    echo "User registered, token: " . substr($token, 0, 20) . "...\n";
}

// Now try login with wrong password
$request3 = Illuminate\Http\Request::create('http://localhost/api/auth/login', 'POST', [
    'email' => 'security@example.com',
    'password' => 'wrongpassword',
]);
$response3 = $kernel->handle($request3);
$results['login_wrong_password'] = [
    'status' => $response3->getStatusCode(),
    'success' => $response3->getStatusCode() === 401,
];
echo "Status: " . $response3->getStatusCode() . " - " . ($response3->getStatusCode() === 401 ? "PASS" : "FAIL") . "\n\n";

// TEST 3: Password benar harus menghasilkan token valid
echo "--- TEST 3: Login with correct password ---\n";
$request4 = Illuminate\Http\Request::create('http://localhost/api/auth/login', 'POST', [
    'email' => 'security@example.com',
    'password' => 'password123',
]);
$response4 = $kernel->handle($request4);
$results['login_correct_password'] = [
    'status' => $response4->getStatusCode(),
    'success' => $response4->getStatusCode() === 200,
];
echo "Status: " . $response4->getStatusCode() . " - " . ($response4->getStatusCode() === 200 ? "PASS" : "FAIL") . "\n";

if (preg_match('/"token":"([^"]+)"/', $response4->getContent(), $matches)) {
    $validToken = $matches[1];
    echo "Token: " . substr($validToken, 0, 20) . "...\n";
    
    // TEST 4: Token invalid harus mendapat HTTP 401
    echo "\n--- TEST 4: Invalid token access ---\n";
    $request5 = Illuminate\Http\Request::create('http://localhost/api/user', 'GET');
    $request5->headers->set('Authorization', 'Bearer invalid-token-xyz');
    $response5 = $kernel->handle($request5);
    $results['invalid_token'] = [
        'status' => $response5->getStatusCode(),
        'success' => $response5->getStatusCode() === 401,
    ];
    echo "Status: " . $response5->getStatusCode() . " - " . ($response5->getStatusCode() === 401 ? "PASS" : "FAIL") . "\n";
    
    // TEST 5: Logout then token invalid
    echo "\n--- TEST 5: Logout then invalid token ---\n";
    $request6 = Illuminate\Http\Request::create('http://localhost/api/auth/logout', 'POST');
    $request6->headers->set('Authorization', 'Bearer ' . $validToken);
    $response6 = $kernel->handle($request6);
    echo "Logout status: " . $response6->getStatusCode() . " - " . ($response6->getStatusCode() === 200 ? "PASS" : "FAIL") . "\n";
    
    // Now try with the same token
    $request7 = Illuminate\Http\Request::create('http://localhost/api/user', 'GET');
    $request7->headers->set('Authorization', 'Bearer ' . $validToken);
    $response7 = $kernel->handle($request7);
    $results['logout_token'] = [
        'status' => $response7->getStatusCode(),
        'success' => $response7->getStatusCode() === 401,
    ];
    echo "Status after logout: " . $response7->getStatusCode() . " - " . ($response7->getStatusCode() === 401 ? "PASS" : "FAIL") . "\n";
}