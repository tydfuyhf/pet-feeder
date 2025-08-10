# -*- coding: utf-8 -*-

import time
import json
import random
import threading
import paho.mqtt.client as paho
from paho import mqtt

# --- MQTT 브로커 및 자격 증명 정보 ---
BROKER_HOST = '58870451efe34c9f83dece69cbf72f38.s1.eu.hivemq.cloud'
BROKER_PORT = 8883
USERNAME = 'feeder01'
PASSWORD = 'Zxasqwgg248~'

# --- 토픽 정의 ---
STATUS_TOPIC = 'feeder/ESP_FEEDER_01/status'
RESPONSE_TOPIC = 'feeder/ESP_FEEDER_01/response'
COMMAND_TOPIC = 'feeder/ESP_FEEDER_01/command'

# --- 테스트를 위한 초기 스케줄 데이터 ---
default_schedules = [
    {"id": 1, "time": "08:00", "amount": 30, "enabled": True},
    {"id": 2, "time": "12:30", "amount": 25, "enabled": True},
    {"id": 3, "time": "19:00", "amount": 35, "enabled": False},
]

# --- 서버 상태를 관리하는 전역 변수 ---
schedules = list(default_schedules)
next_schedule_id = len(schedules) + 1
food_amount_grams = 500
last_feed_time = "N/A"

# --- MQTT 콜백 함수들 ---

def on_connect(client, userdata, flags, rc, properties=None):
    if rc == 0:
        print("✅ MQTT 브로커에 성공적으로 연결되었습니다!")
        client.subscribe(COMMAND_TOPIC, qos=1)
        print(f"👂 토픽 구독 중: {COMMAND_TOPIC}")
    else:
        print(f"❌ 연결 실패, 반환 코드: {rc}. 재연결을 시도합니다.")

def on_message(client, userdata, msg):
    global next_schedule_id, schedules
    
    try:
        payload = json.loads(msg.payload.decode('utf-8'))
        action = payload.get('action')
        
        print(f"\n📬 메시지 수신 [토픽: {msg.topic}]")
        print(f"   내용: {payload}")

        response_payload = None

        if action == 'get_schedules':
            response_payload = {"action": "schedules_list", "schedules": schedules}

        elif action == 'set_schedule':
            schedule_id = payload.get('id')
            
            if schedule_id is None:
                # 스케줄 추가
                temp_id = payload.get('temp_id')
                new_schedule = {
                    "id": int(time.time()),
                    "time": payload.get('time'),
                    "amount": payload.get('amount'),
                }
                schedules.append(new_schedule)
                print(f"🗓️ 스케줄 추가됨: {new_schedule}")

                response_payload = {
                    "action": "schedule_added",
                    "temp_id": temp_id,
                    "id": new_schedule['id'],
                    "time": new_schedule['time'],
                    "amount": new_schedule['amount']
                }
            else:
                # 스케줄 수정 (응답 없음)
                for s in schedules:
                    if s.get('id') == schedule_id:
                        s['time'] = payload.get('time', s['time'])
                        s['amount'] = payload.get('amount', s['amount'])
                        print(f"🔄 스케줄 업데이트됨: {s}")
                        break

        elif action == 'delete_schedule':
            # 스케줄 삭제 (응답 없음)
            id_to_delete = payload.get('id')
            schedules = [s for s in schedules if s.get('id') != id_to_delete]
            print(f"🗑️ 스케줄 삭제됨 (ID: {id_to_delete})")

        if response_payload:
            client.publish(RESPONSE_TOPIC, json.dumps(response_payload), qos=1)
            print(f"� 응답 발송 [토픽: {RESPONSE_TOPIC}]")
            print(f"   내용: {response_payload}")

    except Exception as e:
        print(f"🚨 처리 중 에러 발생: {e}")

def simulate_leftover_feeding_event(client):
    global food_amount_grams, last_feed_time
    
    while True:
        time.sleep(120)
        
        try:
            active_schedules = [s for s in schedules if s.get("enabled")]
            if not active_schedules:
                continue

            target_schedule = random.choice(active_schedules)
            scheduled_amount = target_schedule.get("amount", 0)
            
            eaten_amount = scheduled_amount - random.randint(1, 5)
            if eaten_amount < 0: eaten_amount = 0

            food_amount_grams -= eaten_amount
            last_feed_time = time.strftime('%Y-%m-%d %H:%M:%S')

            history_payload = {
                "id": target_schedule.get("id"),
                "time": target_schedule.get("time"),
                "weight": eaten_amount,
                "food_level_grams": round(food_amount_grams, 2),
                "timestamp": time.time()
            }
            
            client.publish(STATUS_TOPIC, json.dumps(history_payload), qos=1)
            print(f"\n🔔 급식 결과(남은 양) 데이터 자동 발송 [토픽: {STATUS_TOPIC}]")
            print(f"   내용: {history_payload}")
            print(f"   (스케줄 ID {target_schedule.get('id')}: {scheduled_amount}g 중 {eaten_amount}g 급식, {scheduled_amount - eaten_amount}g 남김)")

        except Exception as e:
            print(f"🚨 급식 결과 데이터 발송 중 에러 발생: {e}")

def main():
    client = paho.Client(client_id=f"test_server_{random.randint(0, 1000)}", protocol=paho.MQTTv5)
    client.on_connect = on_connect
    client.on_message = on_message
    client.tls_set(tls_version=mqtt.client.ssl.PROTOCOL_TLS)
    client.username_pw_set(USERNAME, PASSWORD)
    lwt_payload = json.dumps({"device_status": "offline", "reason": "connection_lost"})
    client.will_set(STATUS_TOPIC, payload=lwt_payload, qos=1, retain=True)

    print("🚀 MQTT 테스트 서버를 시작합니다...")
    
    try:
        client.connect(BROKER_HOST, BROKER_PORT)
    except Exception as e:
        # [수정] 연결 실패 시 더 자세한 에러 메시지를 출력합니다.
        print(f"❌ 브로커 연결 실패: {e}")
        return

    feeding_simulation_thread = threading.Thread(target=simulate_leftover_feeding_event, args=(client,), daemon=True)
    feeding_simulation_thread.start()

    try:
        client.loop_forever()
    except KeyboardInterrupt:
        print("\n🛑 사용자에 의해 서버가 중지되었습니다. 정리 중...")
    finally:
        client.publish(STATUS_TOPIC, json.dumps({"device_status": "offline", "reason": "shutdown"}), qos=1, retain=True)
        client.disconnect()
        print("👋 연결이 종료되었습니다.")

if __name__ == '__main__':
    main()