# Infrastruktur für Schulprojekte (Raspberry Pi / Arduino / IoT)

Mehrere kleine Software-/Hardware-Projekte an der Schule (Kennzeichenerkennung/Schranke, MQTT-Broker für Schülerraum, Flipdot-Anzeige). Gemeinsame Anforderung: eine Infrastruktur, die **langlebig, leicht verständlich und wartungsfreundlich** ist – nicht die technisch eleganteste Lösung, da die Projekte über Jahre laufen und ggf. von anderen Personen gewartet werden müssen.

## Details

- [ausgangslage.md](ausgangslage.md) – Ausgangslage und Anforderungen im Detail
- [empfohlenes-muster.md](empfohlenes-muster.md) – Empfohlenes Muster (Git-Repo pro Projekt, systemd statt Docker, MQTT als Klebstoff) + Abwägung gegen Container/CI-CD-Ansatz
- [monitoring-recherche.md](monitoring-recherche.md) – Recherche zu Monitoring & Alarmierung (Uptime Kuma, Healthchecks.io); lokales Monitoring pro Pi entfällt zugunsten des MQTT-Heartbeats, wer die Topics zentral beobachtet ist noch offen
- [offene-punkte.md](offene-punkte.md) – offene Punkte / nächste Schritte

## Beispiel-Dateien

- `beispiele/` – einzelne Bausteine (beispiel-schranke.service)
- `beispiel-projekt/` – komplettes, durchgespieltes Mini-Beispiel, das alle Bausteine zu einem Projekt zusammenfügt (Git-Repo-Struktur, README, setup.sh, systemd-Service mit MQTT-Heartbeat)
