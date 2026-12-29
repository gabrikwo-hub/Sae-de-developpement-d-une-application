<?php
// api/config/db.php

$host = '/home/boss/pgsql/run'; // Unix socket directory
$dbname = 'adepa_db';
$username = 'boss';
$password = '';

try {
    // CRITICAL: The prefix MUST be exactly "pgsql:" (not "postgres:" or "postgresql:")
    $dsn = "pgsql:host=$host;dbname=$dbname";
    
    $pdo = new PDO($dsn, $username, $password);
    
    // Set error mode to exceptions
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
    
} catch (PDOException $e) {
    http_response_code(500);
    die(json_encode([
        "error" => "Connection failed",
        "message" => $e->getMessage(),
        "dsn_tested" => $dsn // This will help us see exactly what PHP is trying to use
    ]));
}
?>