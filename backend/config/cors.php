<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Cross-Origin Resource Sharing (CORS) Configuration
    |--------------------------------------------------------------------------
    |
    | Here you may configure your CORS options. You can allow various origins,
    * methods and headers. Additionally, you can allow credentials and the
    * HTTP method overriding. See the CURLOPT_EXPOSE_HEADER option.
    |
    */

    /*
    |--------------------------------------------------------------------------
    | Origins
    |--------------------------------------------------------------------------
    |
    | Here you want to list the origins which should be allowed to access
    * your API. Cross-origin requests are only allowed if the origin is
    * present in this list. The asterisk "*" can be used as a wildcard.
    |
    */

    'paths' => ['api/*', 'sanctum/csrf-csrf-cookie'],

    'allowed_methods' => ['*'],

    'allowed_origins' => [
        'http://localhost',
        'https://localhost',
        'http://127.0.0.1',
        'https://127.0.0.1',
        'http://10.0.0.1',
        'http://192.168.1.1',
        'http://192.168.1.29',
        'http://192.168.1.29:8000',
        'http://192.168.1.29:8080',
        'http://localhost:8080',
        'http://127.0.0.1:8080',
        'http://10.0.0.2',
        'http://192.168.0.1',
        'http://192.168.0.1:8000',
        '*.localhost',
        '*.local',
    ],

    'allowed_headers' => ['*'],

    'exposed_headers' => [],

    'max_age' => 0,

    'supports_credentials' => true,

];