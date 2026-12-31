export async function chargerCompte() {

    const response = await fetch("../../api/me.php", {
        method: "GET",
        credentials: "same-origin"
    });

    if (!response.ok) {
        window.location.href = "../LoginPage.html";
        return;
    }

    const data = await response.json();

    const roles = data.roles;

    if (roles.includes("benevoles")) {
        document.getElementById("espace-benevoles")
            .style.display = "block";
    }

    if (roles.includes("tresorier")) {
        document.getElementById("espace-tresorier")
            .style.display = "block";
    }

    if (roles.includes("administrateur")) {
        document.getElementById("espace-administrateur")
            .style.display = "block";
    }
}