<?php

return [

    'paths' => ['api/*'],

    'allowed_methods' => ['*'],

    // Semua asal diizinkan (aman untuk tugas kuliah/pengembangan,
    // karena API memakai token Bearer, bukan cookie).
    'allowed_origins' => ['*'],

    'allowed_origins_patterns' => [],

    'allowed_headers' => ['*'],

    'exposed_headers' => [],

    'max_age' => 0,

    'supports_credentials' => false,

];