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

# Afficher les requêtes extraites.
printf '%s\n' "$requests"
