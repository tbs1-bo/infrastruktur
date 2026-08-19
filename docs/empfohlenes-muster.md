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
