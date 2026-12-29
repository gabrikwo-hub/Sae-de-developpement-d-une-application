<?php
// PATCH /activites/{id}  ->  ?id=1&type=atelier
declare(strict_types=1);

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: PATCH, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}
if ($_SERVER['REQUEST_METHOD'] !== 'PATCH') {
    http_response_code(405);
    echo json_encode(['status' => 'error', 'message' => 'Use PATCH'], JSON_UNESCAPED_UNICODE);
    exit;
}

require_once __DIR__ . '/config/db.php';

$id = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT);
if (!$id) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'Use ?id=NUMBER'], JSON_UNESCAPED_UNICODE);
    exit;
}
$type = $_GET['type'] ?? 'atelier';
if ($type !== 'atelier' && $type !== 'evenement') {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'type must be atelier or evenement'], JSON_UNESCAPED_UNICODE);
    exit;
}
$input = json_decode(file_get_contents('php://input'), true) ?? [];

try {
    $stmt = $pdo->prepare('SELECT * FROM modifier_activite(?, ?, ?, ?, ?, ?, ?)');
    $stmt->execute([$type, $id,
        $input['libelle'] ?? null, $input['date'] ?? null, $input['lieu'] ?? null, $input['capacite'] ?? null, $input['nb_min_benevoles'] ?? null]);
    $data = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$data) {
        http_response_code(404);
        echo json_encode(['status' => 'error', 'message' => 'Not found.'], JSON_UNESCAPED_UNICODE);
        exit;
    }

    echo json_encode(['status' => 'success', 'data' => $data], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);

} catch (PDOException $e) {
    error_log("Database error in activite_modifier.php: " . $e->getMessage());

    // 23505 = already exists, 23503 = unknown id, P0001 = our RAISE EXCEPTION
    $codes = ['23505' => 409, '23503' => 400, '23502' => 400, '23514' => 400,
              '22P02' => 400, '22007' => 400, '22008' => 400, '22001' => 400, 'P0001' => 409];
    http_response_code($codes[$e->getCode()] ?? 500);
    echo json_encode([
        'status'  => 'error',
        'message' => isset($codes[$e->getCode()]) ? 'Request refused: check your data.' : 'Internal server error.'
    ], JSON_UNESCAPED_UNICODE);
}
