<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");
if ($_SERVER['REQUEST_METHOD']==='options'){
    http_response_code(200);
    exit();
}
require_once __DIR__ . '/config/db.php';

try {
    $sql = "SELECT
                b.idbenevole, 
                b.nom, 
                b.prenom, 
                b.email, 
                b.numertelephone, 
                b.adresse, 
                b.datearrivee,
                STRING_AGG(c.libelleinterêt, ', ') AS centres_interet
             FROM bénévoles b 
             LEFT JOIN est_interessé ei ON b.idbenevole = ei.idbenevole
             LEFT JOIN centres_d_interêt c ON ei.idinteret = c.idinteret
             GROUP BY b.idbenevole, b.nom, b.prenom, b.email, b.numertelephone, b.adresse, b.datearrivee
             ORDER BY b.nom ASC";   
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "error" => "Error fetching volunteers.",
        "details" => $e->getMessage()
    ]);
}
?>