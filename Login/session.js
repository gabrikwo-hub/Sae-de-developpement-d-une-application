document.addEventListener("DOMContentLoaded", () => {
    fetch("../api/me.php", {
        method: "GET",
        credentials: "same-origin"
    })
        .then(response => {
            if (!response.ok) {
                throw new Error("Impossible de récupérer le profil");
            }
            return response.json();
        })

        .then(result => {
            if (result.status === "success") {
                const utilisateur = result.data;

                console.log(utilisateur);

                document.getElementById("LoginPrenom").textContent =
                    utilisateur.prenom;
            } else {
                window.location.href = "inscription.html";
            }
        })

        .catch(error => {
            console.error("Erreur :", error);
            window.location.href = "inscription.html";
        });
});