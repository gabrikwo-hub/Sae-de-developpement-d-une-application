<?php

declare(strict_types=1);

session_start();

header("Content-Type: application/json; charset=UTF-8");

// Vérifier la méthode HTTP
if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode([
        "status" => "error",
        "message" => "Méthode non autorisée."
    ]);
    exit;
}

require_once __DIR__ . '/config/db.php';

// Récupérer les données
$email = trim($_POST["email"] ?? "");
$motDePasse = $_POST["password"] ?? "";

// Vérifier les données
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    echo json_encode([
        "status" => "error",
        "message" => "Email invalide."
    ]);
    exit;
}

if (strlen($motDePasse) < 12) {
    echo json_encode([
        "status" => "error",
        "message" => "Le mot de passe doit contenir au moins 12 caractères."
    ]);
    exit;
}

try {

    // Vérifier si le compte existe
    $compte = "SELECT MailLogin, Mdp AS mot_de_passe
               FROM Login
               WHERE MailLogin = :email";

    $stmt = $pdo->prepare($compte);
    $stmt->execute([":email" => $email]);

    $utilisateur = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($utilisateur !== false) {

        // Connexion
        if (!password_verify($motDePasse, $utilisateur["mot_de_passe"])) {
            echo json_encode([
                "status" => "error",
                "message" => "Mot de passe incorrect."
            ]);
            exit;
        }

    } else {

        // Création de compte
        $hash = password_hash($motDePasse, PASSWORD_DEFAULT);

        $sql = "INSERT INTO Login (Mdp, MailLogin)
                VALUES (:mot_de_passe, :email)";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            ":email" => $email,
            ":mot_de_passe" => $hash
        ]);
    }

    // Connexion ou inscription réussie
    session_regenerate_id(true);
    $_SESSION['email'] = $email;

    echo json_encode([
        "status" => "success",
        "message" => "Connexion réussie !",
        "redirect" => "pageCompte/compte.html"
    ]);

    exit;

} catch (PDOException $e) {

    error_log("Erreur SQL : " . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        "status" => "error",
        "message" => "Une erreur est survenue."
    ]);

    exit;
}