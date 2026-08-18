# Monitoring & Alarmierung (Diskussion)

Ziel: mitbekommen, wenn ein Pi/Dienst ausfällt (v. a. bei der Schranke sicherheitsrelevant), ohne neues, schweres Tooling einzuführen. Geprüfte Optionen:

## Uptime Kuma
- Sehr populäres, selbst gehostetes Monitoring-Dashboard, Poll-Modell (fragt aktiv Dienste ab)
- **Nicht** in Debian/Ubuntu/Raspberry-Pi-OS-Standardrepos enthalten – Installation nur über Docker oder manuellen Node.js-Build
- Passt nicht gut zur "kein Docker, kein Zusatz-Tooling"-Prämisse dieses Projekts
- Einziges inoffizielles apt-Repo (Codeberg, Einzelperson) – nicht offiziell gepflegt

## Healthchecks.io (self-hosted)
- Open Source, BSD-3-Lizenz, Python/Django (github.com/healthchecks/healthchecks)
- Push-/Heartbeat-Modell: Geräte melden sich selbst ("ich lebe noch"), Alarm wenn Meldung ausbleibt – passt konzeptionell gut zur MQTT-Heartbeat-Idee aus [empfohlenes-muster.md](empfohlenes-muster.md)
- Nicht in Standardrepos, Deployment als Django-App (mit/ohne Docker) – für die Zielsetzung "möglichst simpel" trotzdem noch relativ aufwendig
- Die Marke/Website wirkt kommerziell (gehosteter SaaS-Dienst), Software selbst ist aber frei und lizenzkostenfrei self-hostbar

## Monit — engere Empfehlung für Checks
- Klassisches Unix-Tool (seit 2001), **offizielles Debian/Ubuntu/Raspberry-Pi-OS-Paket** (`apt install monit`)
- Eine einzige Konfigurationsdatei, kein Docker, keine Datenbank, kein Web-Framework
- Prüft Prozesse, Ports, URLs, Systemwerte; kann Dienste automatisch neu starten; kann bei Problemen ein beliebiges Skript ausführen (z. B. Alarmierung per ntfy)
- Unterstützt **MQTT als natives Protokoll** (`protocol mqtt`, seit Monit 5.26.0) für Host-Checks – prüft echten CONNECT/CONNACK-Handshake (optional mit Username/Passwort), nicht nur den offenen TCP-Port. Relevant für den Schülerraum-MQTT-Broker.
- **Grenze:** Monit kann dabei kein bestimmtes Topic abonnieren oder den Payload-Inhalt einer Nachricht prüfen (z. B. "kommt auf `schranke/heartbeat` noch eine aktuelle Nachricht an?"). Dafür Monits `check program`-Funktion nutzen: ein externes Skript wird periodisch ausgeführt, Monit wertet nur den Exit-Code aus (0 = ok). Siehe `beispiele/check_mqtt_topic.py`.
- Einfaches, optionales Web-Interface auf Port 2812
- Nachteil: Paket in den Repos teils etwas veraltet, aber stabil nutzbar

## ntfy — engere Empfehlung für Alarmierung
- Einfacher HTTP-Push-Benachrichtigungsdienst, Open Source (Apache 2.0 / GPLv2), github.com/binwiederhier/ntfy
- Ein einziges statisches Go-Binary, offizielle `.deb`-Pakete, native `arm64`/`armv7`-Builds → läuft direkt auf dem Pi ohne Docker
- `ntfy.sh` ist nur die öffentliche Test-Instanz des Betreibers; eigener self-hosted Server läuft mit demselben Code (`ntfy serve`), unabhängig vom öffentlichen Dienst
- Alarmierung per einfachem `curl -d "Nachricht" https://euer-ntfy-server/topic`, Empfang per App (Android/iOS/Web) oder curl-Abo
- Alternative: Telegram-Bot-API (ebenfalls nur `curl`, aber Bot-Registrierung bei Telegram nötig) – ntfy ist minimalistischer, da kein Account/Bot-Setup

## systemd `OnFailure=` als Klebstoff
- Kein zusätzliches Paket nötig – nutzt nur systemd, das ohnehin auf jedem Pi läuft
- Jede `.service`-Datei kann per `OnFailure=` bei einem Fehlschlag automatisch eine Benachrichtigungs-Unit auslösen, die z. B. `notify.sh` (ntfy) aufruft

## Empfehlung
**Monit** (Prüfung von Diensten/Ports/Hosts) + **ntfy, self-hosted** (Alarmierung) + **systemd `OnFailure=`** als Verbindung zwischen eigenen Services und der Benachrichtigung. Alles nativ installierbar (apt bzw. einzelnes Binary), kein Docker, kein Datenbank-Unterbau, passt zur "einfaches Muster statt Orchestrierung"-Philosophie. Beispiel-Dateien dazu liegen in `beispiele/`:

- `beispiele/notify.sh` – sendet eine Alarmnachricht per ntfy
- `beispiele/notify-telegram.sh` – Alternative per Telegram-Bot
- `beispiele/notify-failure@.service` – systemd-Template-Unit, die bei Fehlschlag eines Dienstes `notify.sh` aufruft
- `beispiele/beispiel-schranke.service` – Beispiel-Servicedatei mit `OnFailure=`-Anbindung
- `beispiele/monitrc-beispiel` – Beispiel-Monit-Konfiguration (Prozess-Check, MQTT-Host-Check, `check program` für Topic-Inhalt)
- `beispiele/check_mqtt_topic.py` – prüft Alter/Inhalt eines MQTT-Heartbeat-Topics (Payload = Unix-Timestamp), Aufruf über Monits `check program`; benötigt `python3-paho-mqtt` (Debian-Paket) oder `pip install paho-mqtt`

Ein komplettes, durchgespieltes Mini-Beispiel, das alle Bausteine zu einem Projekt zusammenfügt (Git-Repo-Struktur, README, `setup.sh`, systemd-Service mit Heartbeat, Monit-Checks, ntfy-Alarmierung), liegt in `beispiel-projekt/`.
