# Beispiel-Projekt

Durchgespieltes Mini-Beispiel für das in der [CLAUDE.md](../CLAUDE.md)
beschriebene Muster: ein einzelnes Pi-Projekt mit eigenem Setup-Skript,
systemd-Service, MQTT-Heartbeat und Monitoring/Alarmierung über Monit + ntfy.

Ersetzt kein echtes Projekt (Kennzeichenerkennung, Flipdot, ...), zeigt aber
die Struktur, die jedes der echten Projekt-Repos übernehmen sollte.

## Hardware / Aufbau

(Platzhalter - hier stünde in einem echten Projekt-Repo die Verkabelung,
verwendete Bauteile, Fotos vom Aufbau etc.)

## Abhängigkeiten

- Raspberry Pi OS (Bookworm oder neuer)
- `python3-paho-mqtt` (Debian-Paket)
- `monit` (Debian-Paket)
- `unattended-upgrades` (Debian-Paket für automatische Sicherheitsupdates)
- Erreichbarer MQTT-Broker (z. B. der gemeinsame Schul-Broker)

## Struktur

- `heartbeat.py` – Platzhalter für die eigentliche Projektlogik; sendet alle
  30 s einen Heartbeat (Unix-Timestamp, retained) an `beispiel-projekt/heartbeat`
- `beispiel-projekt.service` – systemd-Unit, startet `heartbeat.py`, startet
  bei Absturz neu (`Restart=on-failure`), löst bei endgültigem Fehlschlag
  `notify-failure@.service` aus (siehe `../beispiele/`)
- `beispiel-projekt.monitrc` – Monit-Konfiguration: prüft sowohl den Prozess
  als auch den Inhalt des MQTT-Heartbeat-Topics (über `check_mqtt_topic.py`
  aus `../beispiele/`)
- `setup.sh` – einmaliges Setup-Skript für eine frische SD-Karte

## Einrichtung

```bash
git clone <repo-url> beispiel-projekt
cd beispiel-projekt
./setup.sh
```

## Neuaufsetzen / Reflashen

1. Raspberry Pi OS Lite auf neue SD-Karte flashen
2. SSH aktivieren, Netzwerk einrichten
3. Dieses Repo klonen, `./setup.sh` ausführen
4. Heartbeat sollte innerhalb von 30 s im Broker sichtbar sein:
   `mosquitto_sub -t beispiel-projekt/heartbeat`

## Monitoring prüfen

```bash
sudo systemctl status beispiel-projekt.service
sudo monit status beispiel-projekt-heartbeat
```

Bei Ausfall des Dienstes oder ausbleibendem Heartbeat kommt automatisch
eine ntfy-Benachrichtigung über `notify.sh` (Topic/URL dort anpassen).
