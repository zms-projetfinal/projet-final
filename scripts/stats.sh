#!/usr/bin/env bash

# Signaler les erreurs, y compris dans les pipelines.
set -euo pipefail

# Accepter un nom de conteneur et utiliser site par défaut.
container=${1:-site}

# Lire les journaux sans les messages de démarrage d'Apache.
if ! logs=$(docker logs "$container" 2>/dev/null); then
    printf 'Impossible de lire les journaux du conteneur %s.\n' "$container" >&2
    exit 1
fi

# Garder les lignes du journal Apache qui contiennent une requête HTTP.
if ! requests=$(printf '%s\n' "$logs" | grep -E '^([^ ]+ )[^ ]+ [^ ]+ \[[^]]+\] "[^ ]+ [^ ]+ HTTP/[^"]+" [0-9]{3} '); then
    printf 'Aucune visite enregistrée pour %s.\n' "$container" >&2
    exit 1
fi

# Compter toutes les requêtes.
total=$(printf '%s\n' "$requests" | wc -l | tr -d '[:space:]')

# Compter les codes 404 dans la neuvième colonne, y compris si le compte vaut zéro.
errors=$(printf '%s\n' "$requests" | cut -d ' ' -f9 | awk '$0 == "404" { count++ } END { print count+0 }')

# Afficher les compteurs.
printf 'Requêtes : %s\nErreurs 404 : %s\n' "$total" "$errors"
