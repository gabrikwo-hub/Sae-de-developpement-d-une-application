const formulaire = document.querySelector("#ConnexionTableau");

if (formulaire) {
    formulaire.addEventListener("submit", async function(e) {
        e.preventDefault();
        const donnees = new FormData(formulaire);
        const message = document.querySelector("#message");
        message.textContent = "Veuillez patienter...";
        try {
            const reponse = await fetch("../api/auth_login.php", {
                method: "POST",
                body: donnees
            });

            const data = await reponse.json();

            if (data.status === "success") {
                window.location.href = data.redirect;
            } else {
                message.textContent = data.message;
            }

        } catch (error) {
            console.error("Erreur :", error);
            message.textContent =
                "Erreur de communication avec le serveur.";
        }
    });
} else {
    console.error("Formulaire ConnexionTableau introuvable.");
}