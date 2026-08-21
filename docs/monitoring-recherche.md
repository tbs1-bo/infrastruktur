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

## Offener Punkt: zentrale Beobachtung der Heartbeat-Topics
Lokales Monitoring pro Pi (Monit, ntfy, systemd `OnFailure=`-Benachrichtigungen) ist verworfen. Der MQTT-Heartbeat/Status je Projekt (siehe [empfohlenes-muster.md](empfohlenes-muster.md)) übernimmt die Rolle selbst – jeder Pi meldet sich zuverlässig auf MQTT, ohne eigenes lokales Monitoring-Tool.

Noch offen: **wer beobachtet die Heartbeat-/Status-Topics zentral und alarmiert bei Ausbleiben?** Uptime Kuma und Healthchecks.io (s. o.) sind geprüfte Kandidaten dafür, aber noch keine Festlegung.
