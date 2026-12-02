<?php
// Run from the backend directory after Composer installation and .env setup.
use Illuminate\Contracts\Console\Kernel;

require __DIR__.'/../vendor/autoload.php';
$app = require __DIR__.'/../bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();
$config = config('database.connections.mysql');
if (config('database.default') !== 'mysql' || $config['database'] !== 'nyamira_rms') {
    fwrite(STDERR, "Set DB_CONNECTION=mysql and DB_DATABASE=nyamira_rms in .env first.\n");
    exit(1);
}
$dsn = sprintf('mysql:host=%s;port=%d;charset=utf8mb4', $config['host'], $config['port']);
$server = new PDO($dsn, $config['username'], $config['password'], [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
]);
$server->exec(file_get_contents(__DIR__.'/create_database.sql'));
echo "nyamira_rms is ready for migrations.\n";
