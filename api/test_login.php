<?php
require __DIR__ . '/config/db.php';
header('Content-Type: text/plain; charset=utf-8');

$email = 'test@gmail.com';
$motDePasse = 'test';

$stmt = $pdo->prepare('SELECT mdp FROM login WHERE maillogin = ?');
$stmt->execute([$email]);
$hash = $stmt->fetchColumn();

if ($hash === false) {
    exit('E-mail introuvable dans la base');
}
echo 'Debut : ' . substr($hash, 0, 4) . "\n";
echo 'Longueur : ' . strlen($hash) . "\n";
echo password_verify($motDePasse, $hash) ? 'Mot de passe OK' : 'Mot de passe refuse';