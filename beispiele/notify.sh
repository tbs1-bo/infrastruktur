#!/usr/bin/env bash
# Sendet eine Alarm-Nachricht per ntfy (self-hosted) an ein Topic.
# Aufruf: notify.sh "Nachrichtentext"

set -euo pipefail

# Anpassen: URL des selbst gehosteten ntfy-Servers + Topic
NTFY_URL="https://ntfy.eure-schule.example/schranke-alarme"

MESSAGE="${1:?Nutzung: notify.sh \"Nachricht\"}"
HOST="$(hostname)"

curl -fsS \
  -H "Title: Alarm auf ${HOST}" \
  -H "Priority: high" \
  -d "${MESSAGE}" \
  "${NTFY_URL}" >/dev/null
