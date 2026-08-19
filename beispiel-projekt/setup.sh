#!/usr/bin/env bash
# Einmaliges Setup für "beispiel-projekt" auf einer frischen Raspberry-Pi-OS-Installation.
# Zeigt das Muster aus CLAUDE.md: Git-Repo + systemd + einfaches Setup-Skript.
#
# Hinweis: In einem echten, eigenständigen Projekt-Repo lägen notify.sh,
# check_mqtt_topic.py und notify-failure@.service direkt im Repo (kopiert),
# nicht per relativem Pfad in einem Nachbarverzeichnis wie hier in diesem
# gemeinsamen Demo-Ordner.

set -euo pipefail

PROJEKT_DIR="/opt/beispiel-projekt"
SERVICE_USER="beispiel-projekt"
BEISPIELE_DIR="$(dirname "$0")/../beispiele"

echo "==> Pakete installieren"
sudo apt update
sudo apt install -y python3-paho-mqtt monit unattended-upgrades

echo "==> Automatische Sicherheitsupdates aktivieren"
sudo dpkg-reconfigure -f noninteractive unattended-upgrades

echo "==> Dienst-Benutzer anlegen (falls nicht vorhanden)"
id -u "${SERVICE_USER}" &>/dev/null || sudo useradd --system --no-create-home "${SERVICE_USER}"

echo "==> Projektdateien nach ${PROJEKT_DIR} kopieren"
sudo mkdir -p "${PROJEKT_DIR}"
sudo cp heartbeat.py "${PROJEKT_DIR}/"
sudo chmod +x "${PROJEKT_DIR}/heartbeat.py"
sudo chown -R "${SERVICE_USER}:${SERVICE_USER}" "${PROJEKT_DIR}"

echo "==> Alarmierungs-Skripte installieren"
sudo cp "${BEISPIELE_DIR}/notify.sh" /usr/local/bin/notify.sh
sudo cp "${BEISPIELE_DIR}/check_mqtt_topic.py" /usr/local/bin/check_mqtt_topic.py
sudo chmod +x /usr/local/bin/notify.sh /usr/local/bin/check_mqtt_topic.py

echo "==> systemd-Units einrichten"
sudo cp beispiel-projekt.service /etc/systemd/system/
sudo cp "${BEISPIELE_DIR}/notify-failure@.service" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now beispiel-projekt.service

echo "==> Monit-Check einrichten"
sudo cp beispiel-projekt.monitrc /etc/monit/conf.d/
sudo systemctl enable --now monit
sudo systemctl restart monit

echo "Fertig. Status prüfen mit:"
echo "  systemctl status beispiel-projekt.service"
echo "  sudo monit status beispiel-projekt-heartbeat"
