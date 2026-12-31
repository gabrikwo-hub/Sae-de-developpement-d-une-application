import {chargerCompte} from "./compte.js";

document.addEventListener("DOMContentLoaded", () => {
    fetch("../../api/me.php", {
        method: "GET",
        credentials: "same-origin"
    })
        .then(response => {
            if (!response.ok) {
                throw new Error("Impossible de récupérer le profil");
            }
            return response.json();
        })

        .then(async result => {
            if (result.status === "success") {
                const utilisateur = result.data;
                document.getElementById("LoginPrenom").textContent =
                    utilisateur.prenom;

                //charger les éléments avec compte.js
                await chargerCompte();
            } else {
                window.location.href = "../LoginPage.html";
            }
        })

        .catch(error => {
            console.error("Erreur :", error);
            window.location.href = "../LoginPage.html";
        });
});