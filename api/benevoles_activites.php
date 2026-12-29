<?php
declare(strict_types=1);

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header('Content-Type: application/json; charset=utf-8');

require_once __DIR__ . '/config/db.php';

$id = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT);

if ($id === null || $id === false) {
    http_response_code(400);
    echo json_encode([
        'status'  => 'error',
        'message' => 'Invalid or missing volunteer ID. Use ?id=NUMBER'
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

try {
    $stmt = $pdo->prepare('SELECT * FROM get_activites_benevole(?)');
    $stmt->execute([$id]);
    $activites = $stmt->fetchAll();

    echo json_encode([
        'status'      => 'success',
        'id_benevole' => $id,
        'data'        => $activites,
        'count'       => count($activites)
    ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);

}  catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'status'  => 'error',
        // TEMPORARILY SHOW THE REAL ERROR MESSAGE:
        'message' => 'Database error: ' . $e->getMessage() 
    ], JSON_UNESCAPED_UNICODE);
}