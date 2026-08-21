# Empfohlenes Muster (Stand: erste Überlegung, noch nicht umgesetzt)

Bewusst **einfaches, einheitliches Muster statt großer Orchestrierung**:

- Pro Projekt ein eigenes Git-Repo (z. B. selbst gehostet via Gitea oder bei github), mit README, das enthält:
  - Hardware-Verkabelung / Aufbau
  - Abhängigkeiten
  - Anleitung zum Neuaufsetzen/Reflashen der SD-Karte
- Deployment über **systemd-Services** statt Docker/Kubernetes (weniger zusätzliches Tooling, das gepflegt werden muss)
- Reproduzierbare Ersteinrichtung über ein einfaches Ansible-Playbook oder Setup-Skript pro Projekt
- Automatische Sicherheitsupdates auf Linux-Systemen über `unattended-upgrades` aktivieren; größere Versionsupdates und erforderliche Neustarts geplant prüfen
- MQTT-Broker projektübergreifend als gemeinsamer "Klebstoff" nutzen: jeder Pi meldet regelmäßig einen Heartbeat/Status, nicht nur für den Schülerraum-Anwendungsfall
- Leichtgewichtiges Monitoring, z. B. Uptime Kuma, um mitzubekommen, wenn ein Pi/Dienst ausfällt (relevant v. a. bei der Schranke)

## Abwägung

- **Container/CI-CD-Ansatz** (Docker, balenaCloud o. ä.): technisch "sauberer", skaliert besser, aber laufender Pflegeaufwand für zusätzliches Tooling
- **Einfacher Ansatz** (Git + systemd + README + Skript): mehr Wiederholung zwischen Projekten, dafür ohne Vorwissen nachvollziehbar und reparierbar

Bei einer Person/kleinem Team und Projekten, die auch in 5 Jahren noch verständlich sein müssen, überwiegt meist der einfache Ansatz.

## Self-beschreibendes Info-Topic (Vorschlag)

Ergänzung zum Heartbeat-Muster: Jeder Publisher veröffentlicht zusätzlich ein
retained `projects/<projekt-topic>/info`, das Metadaten zum Projekt und eine Liste der
übrigen von ihm genutzten Topics samt Kurzbeschreibung enthält. Damit kann
ein Subscriber (Mensch oder Monitoring-Skript) allein über MQTT herausfinden,
was ein Projekt publiziert, ohne dessen Quellcode lesen zu müssen.

Beispiel aus dem `testat`-Projekt (`mqtt_pub_status.sh`, Topic `projects/testat/info`):

```json
{
  "name": "Testate",
  "description": "Digitale Verwaltung von Testatkarten",
  "maintainer": "Marco Bakera",
  "url": "https://it.tbs1.de/testat",
  "repository_url": "https://github.com/tbs1-bo/testat",
  "topics": [
    {"name": "projects/testat/last_update", "description": "Zeitstempel der letzten Aktualisierung"},
    {"name": "projects/testat/system", "description": "System-Infos: CPU-Load, IP, Hostname, Uptime"},
    {"name": "projects/testat/stats", "description": "Anzahl Nutzer, Karten, Projekte, Meilensteine"},
    {"name": "projects/testat/milestones", "description": "Meilenstein-Statistik (fertig/offen/letzter Abschluss)"}
  ]
}
```
