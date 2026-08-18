#!/usr/bin/env bash
# Alternative zu notify.sh: Alarm per Telegram-Bot senden.
# Voraussetzung: Bot bei @BotFather anlegen, Chat-ID einmalig über
# https://api.telegram.org/bot<TOKEN>/getUpdates ermitteln.
# Aufruf: notify-telegram.sh "Nachrichtentext"

# Documentation:
# https://core.telegram.org/bots/api#sendmessage

set -euo pipefail

# Anpassen: eigener Bot-Token + Chat-ID
#BOT_TOKEN="123456:ABC-DEF-euer-bot-token"
# Chat-ID or username (@username)
#CHAT_ID="123456789"

# @the_tiberius_bot
BOT_TOKEN="8637422963:AAF8qTDSkZLU4aocWul37T4_a57EjfJ-TvI"
CHAT_ID=1020078223 # "@Pintman"

MESSAGE="${1:?Nutzung: notify-telegram.sh \"Nachricht\"}"
HOST="$(hostname)"

# to get chat id:
# echo "https://api.telegram.org/bot${BOT_TOKEN}/getUpdates"
# then look into message.id

curl -fsS -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
  -d chat_id="${CHAT_ID}" \
  -d text="${HOST}: ${MESSAGE}" >/dev/null

