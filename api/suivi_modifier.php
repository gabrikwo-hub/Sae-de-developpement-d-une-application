<?php
// PATCH /suivis-formation/{id}  ->  ?idbenevole=1&idformation=2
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

$idbenevole = filter_input(INPUT_GET, 'idbenevole', FILTER_VALIDATE_INT);
if (!$idbenevole) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'Use ?idbenevole=NUMBER'], JSON_UNESCAPED_UNICODE);
    exit;
}
$idformation = filter_input(INPUT_GET, 'idformation', FILTER_VALIDATE_INT);
if (!$idformation) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'Use ?idformation=NUMBER'], JSON_UNESCAPED_UNICODE);
    exit;
}
$input = json_decode(file_get_contents('php://input'), true) ?? [];

// PostgreSQL wants the text 'true' / 'false'
$absence = isset($input['absence']) ? ($input['absence'] ? 'true' : 'false') : null;

try {
    $stmt = $pdo->prepare('SELECT * FROM modifier_suivi(?, ?, ?, ?, ?, ?, ?)');
    $stmt->execute([$idbenevole, $idformation,
        $input['date_formation'] ?? null, $input['date_renouvellement'] ?? null, $absence,
        $input['evaluation'] ?? null, $input['validation'] ?? null]);
    $data = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$data) {
        http_response_code(404);
        echo json_encode(['status' => 'error', 'message' => 'Follow-up not found.'], JSON_UNESCAPED_UNICODE);
        exit;
    }

    echo json_encode(['status' => 'success', 'data' => $data], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);

} catch (PDOException $e) {
    error_log("Database error in suivi_modifier.php: " . $e->getMessage());

    // 23505 = already exists, 23503 = unknown id, P0001 = our RAISE EXCEPTION
    $codes = ['23505' => 409, '23503' => 400, '23502' => 400, '23514' => 400,
              '22P02' => 400, '22007' => 400, '22008' => 400, '22001' => 400, 'P0001' => 409];
    http_response_code($codes[$e->getCode()] ?? 500);
    echo json_encode([
        'status'  => 'error',
        'message' => isset($codes[$e->getCode()]) ? 'Request refused: check your data.' : 'Internal server error.'
    ], JSON_UNESCAPED_UNICODE);
}
