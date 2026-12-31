<?php
session_start();

// Vérifier si l'utilisateur est connecté
if (!isset($_SESSION['email'])) {
    header("Location: ../LoginPage.html");
    exit;
}

// Récupérer l'email depuis la session
$email = $_SESSION['email'];

// Envoyer les informations au format JSON
header("Content-Type: application/json; charset=UTF-8");

echo json_encode([
    "status" => "success",
    "email" => $email
], JSON_UNESCAPED_UNICODE);

exit;
