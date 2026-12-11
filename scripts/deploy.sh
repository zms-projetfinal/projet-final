#!/usr/bin/env bash

# Arrêter le script dès qu'une commande échoue.
set -Eeuo pipefail

# Indiquer la ligne fautive en cas d'échec.
trap 'printf "Échec du déploiement (ligne %s).\n" "$LINENO" >&2; exit 1' ERR

# Retrouver la racine du dépôt depuis l'emplacement du script.
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

# Récupérer les dernières modifications sans créer de commit de fusion.
git pull --ff-only
