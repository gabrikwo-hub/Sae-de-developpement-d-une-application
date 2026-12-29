<?php
declare(strict_types=1);

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once __DIR__ . '/config/db.php';

try {
    $sql = 'SELECT * FROM "bénévoles" ORDER BY "idbenevole" ASC';
    
    $stmt = $pdo->query($sql);
    $benevoles = $stmt->fetchAll();

    echo json_encode([
        'status' => 'success',
        'data'   => $benevoles,
        'count'  => count($benevoles)
    ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);

} catch (PDOException $e) {

    error_log("Database error in GET /benevoles: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        'status'  => 'error',
        'message' => 'An internal server error occurred while fetching volunteers.'
    ], JSON_UNESCAPED_UNICODE);
}
