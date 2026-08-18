# Infrastruktur für Schulprojekte (Raspberry Pi / Arduino / IoT)

Mehrere kleine Software-/Hardware-Projekte an der Schule (Kennzeichenerkennung/Schranke, MQTT-Broker für Schülerraum, Flipdot-Anzeige). Gemeinsame Anforderung: eine Infrastruktur, die **langlebig, leicht verständlich und wartungsfreundlich** ist – nicht die technisch eleganteste Lösung, da die Projekte über Jahre laufen und ggf. von anderen Personen gewartet werden müssen.

## Details

- [ausgangslage.md](ausgangslage.md) – Ausgangslage und Anforderungen im Detail
- [empfohlenes-muster.md](empfohlenes-muster.md) – Empfohlenes Muster (Git-Repo pro Projekt, systemd statt Docker, MQTT als Klebstoff) + Abwägung gegen Container/CI-CD-Ansatz
- [monitoring-recherche.md](monitoring-recherche.md) – Recherche zu Monitoring & Alarmierung (Uptime Kuma, Healthchecks.io, Monit, ntfy, systemd `OnFailure=`) mit Empfehlung: **Monit + ntfy (self-hosted) + systemd `OnFailure=`**
- [offene-punkte.md](offene-punkte.md) – offene Punkte / nächste Schritte

## Beispiel-Dateien

- `beispiele/` – einzelne Bausteine (notify.sh, notify-telegram.sh, notify-failure@.service, beispiel-schranke.service, monitrc-beispiel, check_mqtt_topic.py)
- `beispiel-projekt/` – komplettes, durchgespieltes Mini-Beispiel, das alle Bausteine zu einem Projekt zusammenfügt (Git-Repo-Struktur, README, setup.sh, systemd-Service mit Heartbeat, Monit-Checks, ntfy-Alarmierung)
