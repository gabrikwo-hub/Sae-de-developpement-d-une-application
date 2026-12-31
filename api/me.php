<?php
// GET /me
declare(strict_types=1);

header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode([
        'status' => 'error',
        'message' => 'Use GET'
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

session_start();

if (!isset($_SESSION['email'])) {
    http_response_code(401);
    echo json_encode([
        'status' => 'error',
        'message' => 'You must log in first.'
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

require_once __DIR__ . '/config/db.php';

try {

    $email = $_SESSION['email'];

    // 1. Récupérer les informations du bénévole
    $stmt = $pdo->prepare('SELECT * FROM get_moi(?)');
    $stmt->execute([$email]);

    $data = $stmt->fetch(PDO::FETCH_ASSOC);

    //Vérifier les rôles
    $sql = "SELECT EXISTS(SELECT 1 FROM bénévoles WHERE email = :email1) AS benevoles,EXISTS(SELECT 1 FROM tresorier WHERE email = :email2) AS tresorier,EXISTS(SELECT 1 FROM investisseur WHERE email = :email3) AS investisseur, EXISTS(SELECT 1 FROM administrateur WHERE email = :email4) AS administrateur";
    $stmt = $pdo->prepare($sql);
    $stmt->execute([
        ':email1' => $email,
        ':email2' => $email,
        ':email3' => $email,
        ':email4' => $email
    ]);

    $result = $stmt->fetch(PDO::FETCH_ASSOC);
    $roles = [];
    foreach (['benevoles', 'administrateur', 'investisseur','tresorier'] as $role) {
        if ($result[$role] === true || $result[$role] === 't' || $result[$role] === '1') {
            $roles[] = $role;
        }
    }

    //Retourner les informations
    echo json_encode([
        'status' => 'success',
        'data' => $data,
        'roles' => $roles
    ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);

} catch (PDOException $e) {

    error_log("Database error in me.php: " . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        'status' => 'error',
        'message' => 'Internal server error.'
    ], JSON_UNESCAPED_UNICODE);
}