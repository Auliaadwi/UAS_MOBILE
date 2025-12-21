<?php

return [
    'paths' => ['api/*', 'sanctum/csrf-cookie'],

    'allowed_methods' => ['*'],

    'allowed_origins' => ['*'], // PENTING UNTUK FLUTTER WEB

    'allowed_headers' => ['*'],

    'supports_credentials' => false,
];
