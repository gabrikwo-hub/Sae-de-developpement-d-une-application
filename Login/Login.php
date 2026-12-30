<?php

require_once __DIR__ . '/../api/config/db.php';

// Vérifier que le formulaire a été envoyé
if ($_SERVER["REQUEST_METHOD"] === "POST") {

    // Récupérer les données
    $email = trim($_POST["email"] ?? "");
    $motDePasse = $_POST["password"] ?? "";

    // Vérifier les données
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        echo("Email invalide");
        die();
    }

    else if (strlen($motDePasse) < 12) {
        echo("Le mot de passe doit contenir au moins 12 caractères");
        die();
    }
    else{
        $hash = password_hash($motDePasse, PASSWORD_DEFAULT);

        //Vérifier si le compte existe
        $compte = "SELECT MailLogin, Mdp FROM Login WHERE MailLogin = :email";
        $stmt = $pdo->prepare($compte);
        $stmt->bindParam(":email", $email);
        $stmt->execute();
        $utilisateur = $stmt->fetch(PDO::FETCH_ASSOC);

        if ($utilisateur !== false) {
            //Si le compte existe
            if (password_verify($motDePasse, $utilisateur["mdp"])) {
                echo ("Connexion réussie");
                //TO DO Connexion au tableau de bord
            } else {
                echo ("Mot de passe incorrect.");
            }
        } else {
            //Création de compte
            // Préparer la requête SQL
            $sql = "INSERT INTO Login (Mdp, MailLogin)
            VALUES (:mot_de_passe, :email)";

            $stmt = $pdo->prepare($sql);

            // Exécuter la requête
            try {

                $stmt->execute([
                    ":email" => $email,
                    ":mot_de_passe" => $hash
                ]);

                echo "Inscription réussie !";

            } catch (PDOException $e) {
                echo "Une erreur est survenue lors de l'inscription.";

            }
        }
    }
}

