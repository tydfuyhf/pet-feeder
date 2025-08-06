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
PASSWORD = 'Zxasqwgg248~' # Consider using environment variables or a config file for sensitive data

# --- Topics ---
STATUS_TOPIC = 'feeder/ESP_FEEDER_01/status'
RESPONSE_TOPIC = 'feeder/ESP_FEEDER_01/response'
COMMAND_TOPIC = 'feeder/ESP_FEEDER_01/command'

# --- Global state ---
current_schedule_id = 1
food_amount = 500  # Initial food amount in grams
schedules = [] # List to store schedule objects: {"id": int, "time": str, "amount": int, "enabled": bool}

# Function to handle connection status changes
def on_connect(client, userdata, flags, rc, properties=None):
    """Callback function for when the client connects to the broker."""
    if rc == 0:
        print("Connected to MQTT Broker!")
        client.subscribe(COMMAND_TOPIC, qos=1)
        print(f"Subscribed to topic: {COMMAND_TOPIC}")
    else:
        print(f"Failed to connect, return code {rc}. Will attempt to reconnect.")

# Function to handle message reception
def on_message(client, userdata, msg):
    """Callback function for when a message is received on a subscribed topic."""
    global current_schedule_id, food_amount, schedules
    print(f"\nReceived message from topic `{msg.topic}`: `{msg.payload.decode()}`")

    try:
        payload = json.loads(msg.payload.decode())
        action = payload.get('action')

        if msg.topic == COMMAND_TOPIC:
            response_payload = {}
            publish_response = True

            if action == 'add_schedule':
                temp_id = payload.get('temp_id') # Temporary ID from Flutter app
                schedule_time = payload.get('time')
                schedule_amount = payload.get('amount')
                schedule_enabled = payload.get('enabled', True) # Default to enabled

                if schedule_time is None or schedule_amount is None:
                    print("Error: 'time' or 'amount' missing in add_schedule payload.")
                    response_payload = {"action": "error", "message": "Missing time or amount", "temp_id": temp_id}
                else:
                    new_id = current_schedule_id
                    current_schedule_id += 1
                    new_schedule = {
                        "id": new_id,
                        "time": schedule_time,
                        "amount": schedule_amount,
                        "enabled": schedule_enabled
                    }
                    schedules.append(new_schedule)
                    print(f"Added schedule: {new_schedule}")

                    response_payload = {
                        "action": "schedule_added",
                        "temp_id": temp_id,
                        "id": new_id,
                        "time": schedule_time,
                        "amount": schedule_amount,
                        "enabled": schedule_enabled
                    }
            
elif action == 'delete_schedule':
                schedule_id_to_delete = payload.get('id')
                if schedule_id_to_delete is None:
                    print("Error: 'id' missing in delete_schedule payload.")
                    response_payload = {"action": "error", "message": "Missing schedule ID"}
                else:
                    original_len = len(schedules)
                    schedules = [s for s in schedules if s['id'] != schedule_id_to_delete]
                    if len(schedules) < original_len:
                        print(f"Deleted schedule with ID: {schedule_id_to_delete}")
                        response_payload = {"action": "schedule_deleted", "id": schedule_id_to_delete, "status": "success"}
                    else:
                        print(f"Schedule ID {schedule_id_to_delete} not found for deletion.")
                        response_payload = {"action": "schedule_deleted", "id": schedule_id_to_delete, "status": "not_found"}

            elif action == 'update_schedule':
                schedule_id_to_update = payload.get('id')
                new_time = payload.get('time')
                new_amount = payload.get('amount')
                new_enabled = payload.get('enabled') # Can be True, False, or None

                if schedule_id_to_update is None:
                    print("Error: 'id' missing in update_schedule payload.")
                    response_payload = {"action": "error", "message": "Missing schedule ID for update"}
                else:
                    updated = False
                    for schedule in schedules:
                        if schedule['id'] == schedule_id_to_update:
                            if new_time is not None:
                                schedule['time'] = new_time
                            if new_amount is not None:
                                schedule['amount'] = new_amount
                            if new_enabled is not None:
                                schedule['enabled'] = new_enabled
                            updated = True
                            print(f"Updated schedule ID {schedule_id_to_update} to: {schedule}")
                            response_payload = {
                                "action": "schedule_updated",
                                "id": schedule['id'],
                                "time": schedule['time'],
                                "amount": schedule['amount'],
                                "enabled": schedule['enabled'],
                                "status": "success"
                            }
                            break
                    if not updated:
                        print(f"Schedule ID {schedule_id_to_update} not found for update.")
                        response_payload = {"action": "schedule_updated", "id": schedule_id_to_update, "status": "not_found"}
            
elif action == 'get_schedules':
                print("Responding with current list of schedules.")
                response_payload = {"action": "schedules_list", "schedules": schedules}

            elif action == 'manual_feed':
                amount_to_feed = payload.get('amount')
                if amount_to_feed is None:
                     print("Error: 'amount' missing in manual_feed payload.")
                     response_payload = {"action": "error", "message": "Missing amount for manual feed"}
                elif not isinstance(amount_to_feed, (int, float)) or amount_to_feed <= 0:
                    print(f"Error: Invalid 'amount' for manual_feed: {amount_to_feed}")
                    response_payload = {"action": "error", "message": "Invalid amount for manual feed"}
                else:
                    print(f"Simulating manual feed of {amount_to_feed}g.")
                    global food_amount # Ensure we're modifying the global
                    if food_amount >= amount_to_feed:
                        food_amount -= amount_to_feed
                        print(f"Food dispensed. Remaining food: {food_amount}g")
                        response_payload = {
                            "action": "feed_response",
                            "status": "success",
                            "amount_dispensed": amount_to_feed,
                            "food_remaining": food_amount
                        }
                    else:
                        print(f"Not enough food for manual feed. Requested: {amount_to_feed}g, Available: {food_amount}g")
                        response_payload = {
                            "action": "feed_response",
                            "status": "error",
                            "message": "Not enough food",
                            "food_remaining": food_amount
                        }
            
elif action == 'toggle_schedule': # For enabling/disabling a schedule
                schedule_id_to_toggle = payload.get('id')
                enable_flag = payload.get('enabled') # Expects true or false

                if schedule_id_to_toggle is None or enable_flag is None:
                    print("Error: 'id' or 'enabled' missing in toggle_schedule payload.")
                    response_payload = {"action": "error", "message": "Missing id or enabled state for toggle"}
                else:
                    toggled = False
                    for schedule in schedules:
                        if schedule['id'] == schedule_id_to_toggle:
                            schedule['enabled'] = bool(enable_flag)
                            toggled = True
                            print(f"Toggled schedule ID {schedule_id_to_toggle} to enabled={schedule['enabled']}")
                            response_payload = {
                                "action": "schedule_toggled",
                                "id": schedule['id'],
                                "enabled": schedule['enabled'],
                                "status": "success"
                            }
                            break
                    if not toggled:
                        print(f"Schedule ID {schedule_id_to_toggle} not found for toggle.")
                        response_payload = {"action": "schedule_toggled", "id": schedule_id_to_toggle, "status": "not_found"}

            else:
                print(f"Unknown action: {action}")
                response_payload = {"action": "unknown_command", "received_action": action}

            if publish_response and response_payload: 
                client.publish(RESPONSE_TOPIC, json.dumps(response_payload), qos=1)
                print(f"Sent response to topic `{RESPONSE_TOPIC}`: {json.dumps(response_payload)}")

    except json.JSONDecodeError:
        print("Received message is not a valid JSON. Ignoring.")
        client.publish(RESPONSE_TOPIC, json.dumps({"action": "error", "message": "Invalid JSON payload"}), qos=1)
    except Exception as e:
        print(f"An error occurred in on_message: {e}")
        client.publish(RESPONSE_TOPIC, json.dumps({"action": "error", "message": f"Server error: {str(e)}"}), qos=1)

# Function to periodically publish status messages
def publish_status_periodically(client):
    """Thread function to publish a status message every few seconds."""
    global food_amount 
    while True:
        active_schedules = [s for s in schedules if s.get("enabled", False)]
        status_payload = {
            "timestamp": time.time(),
            "food_level_grams": food_amount, 
            "last_feed_time": "N/A", # This should be updated after an actual feed
            "upcoming_schedule_id": "N/A", # Placeholder, needs better logic
            "device_status": "online", 
            "error_message": None, 
            "active_schedules_count": len(active_schedules)
        }

        print(f"Publishing status update to topic: {STATUS_TOPIC}: {status_payload}")
        client.publish(STATUS_TOPIC, json.dumps(status_payload), qos=1)
        time.sleep(10) 

def main():
    """Main function to set up and run the MQTT client."""
    client = paho.Client(client_id=f"test_server_{random.randint(0,1000)}", userdata=None, protocol=paho.MQTTv5)
    client.on_connect = on_connect
    client.on_message = on_message
    
    client.tls_set(tls_version=mqtt.client.ssl.PROTOCOL_TLS)
    client.username_pw_set(USERNAME, PASSWORD)

    lwt_payload = json.dumps({"device_status": "offline", "reason": "connection_lost"})
    client.will_set(STATUS_TOPIC, payload=lwt_payload, qos=1, retain=True)

    print("Connecting to MQTT Broker...")
    try:
        client.connect(BROKER_HOST, BROKER_PORT, keepalive=60)
    except Exception as e:
        print(f"Connection failed: {e}")
        return 

    publisher_thread = threading.Thread(target=publish_status_periodically, args=(client,), daemon=True)
    publisher_thread.start()

    try:
        client.loop_forever()
    except KeyboardInterrupt:
        print("Disconnecting gracefully...")
    finally:
        client.publish(STATUS_TOPIC, json.dumps({"device_status": "offline", "reason": "shutdown"}), qos=1, retain=True)
        client.disconnect()
        print("Disconnected.")

if __name__ == '__main__':
    main()
