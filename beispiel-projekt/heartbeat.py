#!/usr/bin/env python3
"""
Platzhalter für die eigentliche Projektlogik (z. B. Kennzeichenerkennung,
Flipdot-Ansteuerung). Sendet alle 30 Sekunden einen Heartbeat (aktueller
Unix-Timestamp) an ein MQTT-Topic, retained - siehe CLAUDE.md, Abschnitt
"Empfohlenes Muster" (projektübergreifender Status per MQTT).

In einem echten Projekt würde dieser Heartbeat-Aufruf neben der
eigentlichen Arbeit im selben Prozess mitlaufen, nicht als Selbstzweck.

Abhängigkeit: python3-paho-mqtt (Debian-Paket) oder "pip install paho-mqtt".
"""

import time

import paho.mqtt.client as mqtt

BROKER_HOST = "localhost"
BROKER_PORT = 1883
TOPIC = "beispiel-projekt/heartbeat"
INTERVAL_SECONDS = 30


def main():
    client = mqtt.Client()
    client.connect(BROKER_HOST, BROKER_PORT, keepalive=60)
    client.loop_start()

    try:
        while True:
            client.publish(TOPIC, payload=str(int(time.time())), qos=1, retain=True)
            time.sleep(INTERVAL_SECONDS)
    finally:
        client.loop_stop()
        client.disconnect()


if __name__ == "__main__":
    main()
