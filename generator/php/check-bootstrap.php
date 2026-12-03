<?php
// Test bootstrap for generator/php/check.sh: loads PHPUnit (and PHPStan) from the shared tool
// directory and the package's own classes by its composer.json PSR-4 map, in place of the
// vendor/autoload.php that `composer install` would write into the package.

declare(strict_types=1);

require getenv('PHP_TOOLS') . '/vendor/autoload.php';

$package = getenv('PHP_PACKAGE') ?: getcwd();
$composer = json_decode((string) file_get_contents($package . '/composer.json'), true, 512, JSON_THROW_ON_ERROR);
$map = $composer['autoload-dev']['psr-4'] + $composer['autoload']['psr-4'];
uksort($map, static fn (string $a, string $b): int => strlen($b) <=> strlen($a));
spl_autoload_register(static function (string $class) use ($map, $package): void {
    foreach ($map as $prefix => $dir) {
        if (str_starts_with($class, $prefix)) {
            $file = $package . '/' . $dir . str_replace('\\', '/', substr($class, strlen($prefix))) . '.php';
            if (is_file($file)) {
                require $file;
                return;
            }
        }
    }
});
