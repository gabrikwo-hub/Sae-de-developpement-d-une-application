<?php
// GET /bilans/export  (downloads a CSV file)
declare(strict_types=1);

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode(['status' => 'error', 'message' => 'Use GET'], JSON_UNESCAPED_UNICODE);
    exit;
}

require_once __DIR__ . '/config/db.php';

try {
    $data = $pdo->query('SELECT * FROM indicateurs_synthese()')->fetch(PDO::FETCH_ASSOC);

    header('Content-Type: text/csv; charset=UTF-8');
    header('Content-Disposition: attachment; filename="bilan.csv"');

    $file = fopen('php://output', 'w');
    fputcsv($file, ['indicateur', 'valeur'], ';', '"', '');
    foreach ($data as $name => $value) {
        fputcsv($file, [$name, $value], ';', '"', '');
    }
    fclose($file);

} catch (PDOException $e) {
    error_log("Database error in bilans_export.php: " . $e->getMessage());

    // 23505 = already exists, 23503 = unknown id, P0001 = our RAISE EXCEPTION
    $codes = ['23505' => 409, '23503' => 400, '23502' => 400, '23514' => 400,
              '22P02' => 400, '22007' => 400, '22008' => 400, '22001' => 400, 'P0001' => 409];
    http_response_code($codes[$e->getCode()] ?? 500);
    echo json_encode([
        'status'  => 'error',
        'message' => isset($codes[$e->getCode()]) ? 'Request refused: check your data.' : 'Internal server error.'
    ], JSON_UNESCAPED_UNICODE);
}
