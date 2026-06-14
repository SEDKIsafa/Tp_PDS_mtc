#!/bin/bash

set -u

PORT="${1:-3000}"
HOST="${2:-localhost}"
COUNT="${3:-20}"
INPUT_FILE="${4:-lignes.txt}"
DELAY="${5:-0.1}"

if [ ! -x "./mtc_client" ]; then
    echo "Erreur : ./mtc_client est introuvable ou non executable."
    echo "Compile d'abord avec : make"
    exit 1
fi

if [ ! -f "$INPUT_FILE" ]; then
    echo "Erreur : fichier d'entree '$INPUT_FILE' introuvable."
    exit 1
fi

echo "Lancement de $COUNT clients vers $HOST:$PORT avec le fichier $INPUT_FILE"
echo "Delai entre deux lancements: ${DELAY}s"

for i in $(seq 1 "$COUNT"); do
    ./mtc_client -b "$INPUT_FILE" "$HOST" "$PORT" "client_$i" &
    sleep "$DELAY"
done

wait

echo "Tous les clients batch ont termine."
echo "verifier les zombies avec : ps -el | grep mtc"
