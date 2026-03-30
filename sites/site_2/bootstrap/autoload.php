<?php

/**
 * Site-Specific Autoloader
 *
 * Since vendor/ is symlinked from the root project, the Composer autoloader
 * maps App\, Database\Factories\, and Database\Seeders\ to the ROOT app/ directory.
 *
 * This prepend autoloader ensures those namespaces resolve to THIS site's
 * directories instead, allowing each site to have its own controllers,
 * models, factories, and seeders.
 */

spl_autoload_register(function (string $class): void {
    $namespaces = [
        'App\\' => __DIR__ . '/../app/',
        'Database\\Factories\\' => __DIR__ . '/../database/factories/',
        'Database\\Seeders\\' => __DIR__ . '/../database/seeders/',
    ];

    foreach ($namespaces as $prefix => $baseDir) {
        if (str_starts_with($class, $prefix)) {
            $relativeClass = substr($class, strlen($prefix));
            $file = $baseDir . str_replace('\\', '/', $relativeClass) . '.php';

            if (file_exists($file)) {
                require $file;
            }

            return;
        }
    }
}, prepend: true);
