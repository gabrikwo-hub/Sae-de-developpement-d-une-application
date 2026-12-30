const formulaire = document.querySelector("#ConnexionTableau");

//Permet d'afficher les différents messages d'erreur sans bloquer la page
formulaire.addEventListener("submit", async function(e) {
    e.preventDefault();

    const donnees = new FormData(formulaire);

    const reponse = await fetch("/../api/auth_login.php", {
        method: "POST",
        body: donnees
    });

    const resultat = await reponse.text();

    document.querySelector("#message").textContent = resultat;
});