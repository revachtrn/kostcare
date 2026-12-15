<?php
require_once __DIR__ . '/vendor/autoload.php';
echo "Laravel autoload OK\n";
$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);
echo "Laravel app OK\n";