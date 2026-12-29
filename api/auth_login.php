<?php
// POST /auth/login
declare(strict_types=1);

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['status' => 'error', 'message' => 'Use POST'], JSON_UNESCAPED_UNICODE);
    exit;
}

require_once __DIR__ . '/config/db.php';

$input = json_decode(file_get_contents('php://input'), true) ?? [];

foreach (['email', 'password'] as $field) {
    if (!isset($input[$field]) || $input[$field] === '') {
        http_response_code(400);
        echo json_encode(['status' => 'error', 'message' => "Missing field: $field"], JSON_UNESCAPED_UNICODE);
        exit;
    }
}

try {
    $stmt = $pdo->prepare('SELECT mdp FROM login WHERE maillogin = ?');
    $stmt->execute([$input['email']]);
    $hash = $stmt->fetchColumn();

    if (!$hash || !password_verify((string) $input['password'], $hash)) {
        http_response_code(401);
        echo json_encode(['status' => 'error', 'message' => 'Wrong email or password.'], JSON_UNESCAPED_UNICODE);
        exit;
    }

    session_start();
    session_regenerate_id(true);
    $_SESSION['email'] = $input['email'];

    echo json_encode(['status' => 'success', 'email' => $input['email']], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);

} catch (PDOException $e) {
    error_log("Database error in auth_login.php: " . $e->getMessage());

    // 23505 = already exists, 23503 = unknown id, P0001 = our RAISE EXCEPTION
    $codes = ['23505' => 409, '23503' => 400, '23502' => 400, '23514' => 400,
              '22P02' => 400, '22007' => 400, '22008' => 400, '22001' => 400, 'P0001' => 409];
    http_response_code($codes[$e->getCode()] ?? 500);
    echo json_encode([
        'status'  => 'error',
        'message' => isset($codes[$e->getCode()]) ? 'Request refused: check your data.' : 'Internal server error.'
    ], JSON_UNESCAPED_UNICODE);
}
