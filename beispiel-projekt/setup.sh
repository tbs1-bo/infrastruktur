#!/usr/bin/env bash
# Einmaliges Setup für "beispiel-projekt" auf einer frischen Raspberry-Pi-OS-Installation.
# Zeigt das Muster aus CLAUDE.md: Git-Repo + systemd + einfaches Setup-Skript.
#
set -euo pipefail

PROJEKT_DIR="/opt/beispiel-projekt"
SERVICE_USER="beispiel-projekt"

echo "==> Pakete installieren"
sudo apt update
sudo apt install -y python3-paho-mqtt unattended-upgrades

echo "==> Automatische Sicherheitsupdates aktivieren"
sudo dpkg-reconfigure -f noninteractive unattended-upgrades

echo "==> Dienst-Benutzer anlegen (falls nicht vorhanden)"
id -u "${SERVICE_USER}" &>/dev/null || sudo useradd --system --no-create-home "${SERVICE_USER}"

echo "==> Projektdateien nach ${PROJEKT_DIR} kopieren"
sudo mkdir -p "${PROJEKT_DIR}"
sudo cp heartbeat.py "${PROJEKT_DIR}/"
sudo chmod +x "${PROJEKT_DIR}/heartbeat.py"
sudo chown -R "${SERVICE_USER}:${SERVICE_USER}" "${PROJEKT_DIR}"

echo "==> systemd-Unit einrichten"
sudo cp beispiel-projekt.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now beispiel-projekt.service

echo "Fertig. Status prüfen mit:"
echo "  systemctl status beispiel-projekt.service"
