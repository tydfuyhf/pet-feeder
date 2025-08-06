import time
import json
import random
import threading
import paho.mqtt.client as paho
from paho import mqtt

# --- MQTT Broker and Credentials ---
BROKER_HOST = '58870451efe34c9f83dece69cbf72f38.s1.eu.hivemq.cloud'
BROKER_PORT = 8883
USERNAME = 'feeder01'
PASSWORD = 'Zxasqwgg248~'

# --- Topics ---
STATUS_TOPIC = 'feeder/ESP_FEEDER_01/status'
RESPONSE_TOPIC = 'feeder/ESP_FEEDER_01/response'
COMMAND_TOPIC = 'feeder/ESP_FEEDER_01/command' # Simulating a command topic for the app to publish to

# --- Global state ---
current_schedule_id = 1
food_amount = 500

# Function to handle connection status changes
def on_connect(client, userdata, flags, rc, properties=None):
    """Callback function for when the client connects to the broker."""
    if rc == 0:
        print("Connected to MQTT Broker!")
        # Subscribe to topics where the Flutter app will publish messages
        client.subscribe(COMMAND_TOPIC, qos=1)
        print(f"Subscribed to topic: {COMMAND_TOPIC}")
    else:
        print(f"Failed to connect, return code {rc}")
        client.reconnect()

# Function to handle message reception
def on_message(client, userdata, msg):
    """Callback function for when a message is received on a subscribed topic."""
    global current_schedule_id
    print(f"\nReceived message from topic `{msg.topic}`: `{msg.payload.decode()}`")

    try:
        payload = json.loads(msg.payload.decode())
        if msg.topic == COMMAND_TOPIC and payload.get('action') == 'add_schedule':
            temp_id = payload.get('temp_id')
            schedule_time = payload.get('time')
            schedule_amount = payload.get('amount')

            # Simulate ESP32 assigning a new ID
            new_id = current_schedule_id
            current_schedule_id += 1

            # Prepare the confirmation response
            response_payload = {
                "action": "schedule_added",
                "temp_id": temp_id,
                "id": new_id,
                "time": schedule_time,
                "amount": schedule_amount
            }
            
            # Publish the confirmation back to the response topic
            print(f"Sending confirmation to Flutter on topic: {RESPONSE_TOPIC}")
            client.publish(RESPONSE_TOPIC, json.dumps(response_payload), qos=1)

    except json.JSONDecodeError:
        print("Received message is not a valid JSON. Ignoring.")
    except Exception as e:
        print(f"An error occurred: {e}")

# Function to periodically publish status messages
def publish_status_periodically(client):
    """Thread function to publish a status message every few seconds."""
    global food_amount
    while True:
        # Simulate a small change in food amount
        if food_amount > 0:
            food_amount -= random.randint(0, 5)
            if food_amount < 0:
                food_amount = 0

        # Create status payload
        status_payload = {
            "amount_remaining": food_amount,
            "last_feed_time": time.strftime("%H:%M:%S")
        }

        print(f"Publishing status update to topic: {STATUS_TOPIC}")
        client.publish(STATUS_TOPIC, json.dumps(status_payload), qos=1)
        time.sleep(10) # Publish every 10 seconds

def main():
    """Main function to set up and run the MQTT client."""
    client = paho.Client(client_id="", userdata=None, protocol=paho.MQTTv5)
    client.on_connect = on_connect
    client.on_message = on_message
    
    # Set up TLS and authentication
    client.tls_set(tls_version=mqtt.client.ssl.PROTOCOL_TLS)
    client.username_pw_set(USERNAME, PASSWORD)

    # Connect to the broker
    print("Connecting to MQTT Broker...")
    client.connect(BROKER_HOST, BROKER_PORT)

    # Start a background thread to publish status messages
    publisher_thread = threading.Thread(target=publish_status_periodically, args=(client,), daemon=True)
    publisher_thread.start()

    # Start the network loop
    client.loop_forever()

if __name__ == '__main__':
    main()
