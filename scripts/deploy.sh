#!/usr/bin/env bash

# Arrêter le script dès qu'une commande échoue.
set -Eeuo pipefail

# Indiquer la ligne fautive en cas d'échec.
trap 'printf "Échec du déploiement (ligne %s).\n" "$LINENO" >&2; exit 1' ERR

# Retrouver la racine du dépôt depuis l'emplacement du script.
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

# Récupérer les dernières modifications sans créer de commit de fusion.
git pull --ff-only

# Construire l'image avant de remplacer le conteneur existant.
docker build -t projet-final .

# Chercher le conteneur existant sans masquer un éventuel échec de Docker.
existing=$(docker ps -aq --filter 'name=^/site$')

# Supprimer l'ancien conteneur seulement s'il existe.
if [[ -n "$existing" ]]; then
    # Arrêter et supprimer l'ancien conteneur.
    docker rm -f "$existing"
fi

# Publier Apache sur le port 8081 du serveur Ubuntu.
docker run -d --name site -p 8081:80 projet-final

# Attendre brièvement que le serveur Apache réponde.
curl --fail --silent --show-error --retry 5 --retry-connrefused --retry-delay 1 --max-time 5 --output /dev/null http://localhost:8081/

# Confirmer que le site répond.
printf 'Déploiement réussi\n'
