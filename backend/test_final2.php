<?php
require __DIR__ . '/vendor/autoload.php';
$app = require __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);

// TEST 1: Register
echo "=== TEST 1: Register ===\n";
$r1 = Illuminate\Http\Request::create('http://localhost/api/auth/register', 'POST', [
    'name' => 'Test User4',
    'email' => 'test4@example.com',
    'password' => 'password123',
    'password_confirmation' => 'password123',
]);
$resp1 = $kernel->handle($r1);
echo "Status: " . $resp1->getStatusCode() . " - " . ($resp1->getStatusCode() === 201 ? "PASS" : "FAIL") . "\n";
echo "Body: " . substr($resp1->getContent(), 0, 100) . "\n\n";

// TEST 2: Login
echo "=== TEST 2: Login ===\n";
$r2 = Illuminate\Http\Request::create('http://localhost/api/auth/login', 'POST', [
    'email' => 'test4@example.com',
    'password' => 'password123',
]);
$resp2 = $kernel->handle($r2);
echo "Status: " . $resp2->getStatusCode() . " - " . ($resp2->getStatusCode() === 200 ? "PASS" : "FAIL") . "\n";
echo "Body: " . substr($resp2->getContent(), 0, 100) . "\n\n";

// Extract token
$token = null;
if (preg_match('/"token":"([^"]+)"/', $resp2->getContent(), $m)) {
    $token = $m[1];
    echo "Token: " . substr($token, 0, 20) . "...\n\n";
}

// TEST 3: Get user with token
echo "=== TEST 3: Get User With Token ===\n";
$r3 = Illuminate\Http\Request::create('http://localhost/api/user', 'GET');
$r3->headers->set('Authorization', 'Bearer ' . $token);
$resp3 = $kernel->handle($r3);
echo "Status: " . $resp3->getStatusCode() . " - " . ($resp3->getStatusCode() === 200 ? "PASS" : "FAIL") . "\n";
echo "Body: " . substr($resp3->getContent(), 0, 100) . "\n\n";

// TEST 4: Get user WITHOUT token (should fail)
echo "=== TEST 4: Get User Without Token ===\n";
$r4 = Illuminate\Http\Request::create('http://localhost/api/user', 'GET');
$resp5 = $kernel->handle($r4);
echo "Status: " . $resp5->getStatusCode() . " - " . ($resp5->getStatusCode() === 401 ? "PASS" : "FAIL") . "\n";
echo "Body: " . substr($resp5->getContent(), 0, 100) . "\n\n";

// TEST 5: Logout
echo "=== TEST 5: Logout ===\n";
$r6 = Illuminate\Http\Request::create('http://localhost/api/auth/logout', 'POST');
$r6->headers->set('Authorization', 'Bearer ' . $token);
$resp6 = $kernel->handle($r6);
echo "Status: " . $resp6->getStatusCode() . " - " . ($resp6->getStatusCode() === 200 ? "PASS" : "FAIL") . "\n";
echo "Body: " . substr($resp6->getContent(), 0, 100) . "\n\n";

// TEST 6: Get user after logout (should fail)
echo "=== TEST 6: Get User After Logout ===\n";
$r7 = Illuminate\Http\Request::create('http://localhost/api/user', 'GET');
$r7->headers->set('Authorization', 'Bearer ' . $token);
$resp7 = $kernel->handle($r7);
echo "Status: " . $resp7->getStatusCode() . " - " . ($resp7->getStatusCode() === 401 ? "PASS" : "FAIL") . "\n";
echo "Body: " . substr($resp7->getContent(), 0, 100) . "\n\n";

// TEST 7: Login again after logout (should succeed)
echo "=== TEST 7: Re-Login After Logout ===\n";
$r8 = Illuminate\Http\Request::create('http://localhost/api/auth/login', 'POST', [
    'email' => 'test4@example.com',
    'password' => 'password123',
]);
$resp8 = $kernel->handle($r8);
echo "Status: " . $resp8->getStatusCode() . " - " . ($resp8->getStatusCode() === 200 ? "PASS" : "FAIL") . "\n";
echo "Body: " . substr($resp8->getContent(), 0, 100) . "\n\n";

echo "=== ALL TESTS COMPLETE ===\n";
?>