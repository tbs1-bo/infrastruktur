#!/usr/bin/env python3
"""
Prueft, ob auf einem MQTT-Topic ein aktueller Heartbeat angekommen ist.
Fuer Monits native "protocol mqtt"-Pruefung reicht das nicht aus (nur
Connect-Check, kein Topic-/Payload-Zugriff) - dieses Skript schliesst
die Luecke und wird von Monit ueber "check program" aufgerufen.

Erwartet, dass der Publisher den aktuellen Unix-Timestamp als Payload
sendet, retained=True, z. B.:
    mosquitto_pub -r -t schranke/heartbeat -m "$(date +%s)"

Abhaengigkeit: python3-paho-mqtt (Debian/Raspberry Pi OS Paket)
oder "pip install paho-mqtt".

Exit-Codes:
    0 = Heartbeat aktuell
    1 = Heartbeat fehlt, zu alt oder ungueltig
    2 = Verbindung zum Broker fehlgeschlagen
"""

import argparse
import sys
import threading
import time

import paho.mqtt.client as mqtt


def parse_args():
    parser = argparse.ArgumentParser(description="MQTT-Heartbeat-Check für Monit")
    parser.add_argument("--host", default="localhost")
    parser.add_argument("--port", type=int, default=1883)
    parser.add_argument("--topic", required=True)
    parser.add_argument("--max-age", type=int, default=120, help="Maximal erlaubtes Alter in Sekunden")
    parser.add_argument("--timeout", type=int, default=10, help="Wartezeit auf Nachricht in Sekunden")
    parser.add_argument("--username")
    parser.add_argument("--password")
    return parser.parse_args()


def main():
    args = parse_args()
    payload_holder = {}
    message_received = threading.Event()

    def on_connect(client, userdata, flags, rc, properties=None):
        if rc == 0:
            client.subscribe(args.topic)
        else:
            print(f"FEHLER: Verbindung vom Broker abgelehnt (rc={rc})")

    def on_message(client, userdata, msg):
        payload_holder["payload"] = msg.payload.decode(errors="replace")
        message_received.set()

    client = mqtt.Client()
    if args.username:
        client.username_pw_set(args.username, args.password)
    client.on_connect = on_connect
    client.on_message = on_message

    try:
        client.connect(args.host, args.port, keepalive=args.timeout)
    except Exception as exc:
        print(f"FEHLER: Verbindung zu {args.host}:{args.port} fehlgeschlagen: {exc}")
        return 2

    client.loop_start()
    received = message_received.wait(timeout=args.timeout)
    client.loop_stop()
    client.disconnect()

    if not received:
        print(f"FEHLER: Keine (retained) Nachricht auf Topic '{args.topic}' innerhalb von {args.timeout}s erhalten")
        return 1

    payload = payload_holder["payload"]
    try:
        timestamp = float(payload)
    except ValueError:
        print(f"FEHLER: Payload ist kein Zeitstempel: '{payload}'")
        return 1

    age = time.time() - timestamp
    if age > args.max_age:
        print(f"FEHLER: Heartbeat ist {age:.0f}s alt (Limit: {args.max_age}s)")
        return 1

    print(f"OK: Heartbeat ist {age:.0f}s alt")
    return 0


if __name__ == "__main__":
    sys.exit(main())
