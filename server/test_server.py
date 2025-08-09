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
# ESP32(서버)가 현재 상태를 주기적으로 발행하는 토픽
STATUS_TOPIC = 'feeder/ESP_FEEDER_01/status'
# ESP32(서버)가 앱의 명령에 대한 결과를 응답하는 토픽
RESPONSE_TOPIC = 'feeder/ESP_FEEDER_01/response'
# 앱이 ESP32(서버)에 명령을 내리는 토픽
COMMAND_TOPIC = 'feeder/ESP_FEEDER_01/command'

# --- 서버 상태를 관리하는 전역 변수 ---
# 스케줄 목록을 저장하는 리스트. 각 스케줄은 딕셔너리 형태.
# 예: {"id": 1, "time": "08:00", "amount": 30, "enabled": True}
schedules = [
    {"id": 1, "time": "08:00", "amount": 30, "enabled": True},
    {"id": 2, "time": "12:30", "amount": 25, "enabled": True},
    {"id": 3, "time": "19:00", "amount": 35, "enabled": False},
]
# 다음 스케줄에 할당될 고유 ID
next_schedule_id = 1
# 현재 남아있는 사료의 양 (그램 단위)
food_amount_grams = 500
# 마지막으로 급식한 시간
last_feed_time = "N/A"

# --- MQTT 콜백 함수들 ---

def on_connect(client, userdata, flags, rc, properties=None):
    """브로커에 성공적으로 연결되었을 때 호출되는 콜백 함수"""
    if rc == 0:
        print("✅ MQTT 브로커에 성공적으로 연결되었습니다!")
        # 앱으로부터 명령을 받기 위해 COMMAND_TOPIC을 구독합니다.
        client.subscribe(COMMAND_TOPIC, qos=1)
        print(f"👂 토픽 구독 중: {COMMAND_TOPIC}")
    else:
        print(f"❌ 연결 실패, 반환 코드: {rc}. 재연결을 시도합니다.")

def on_message(client, userdata, msg):
    """구독 중인 토픽에 메시지가 도착했을 때 호출되는 콜백 함수"""
    global next_schedule_id, food_amount_grams, schedules, last_feed_time
    
    try:
        # 수신된 메시지를 UTF-8로 디코딩하고 JSON으로 파싱합니다.
        payload = json.loads(msg.payload.decode('utf-8'))
        action = payload.get('action')
        
        print(f"\n📬 메시지 수신 [토픽: {msg.topic}]")
        print(f"   내용: {payload}")

        response_payload = {} # 앱에 보낼 응답 페이로드

        # --- 수신된 'action'에 따라 로직 분기 ---

        if action == 'get_schedules':
            # 현재 저장된 모든 스케줄 목록을 앱에 보내줍니다.
            response_payload = {"action": "schedules_list", "schedules": schedules}

        elif action == 'add_schedule':
            # 앱에서 새로운 스케줄을 추가하라는 요청을 처리합니다.
            temp_id = payload.get('temp_id')
            new_schedule = {
                "id": next_schedule_id,
                "time": payload.get('time'),
                "amount": payload.get('amount'),
                "enabled": True  # 기본적으로 활성화 상태로 추가
            }
            schedules.append(new_schedule)
            print(f"🗓️ 스케줄 추가됨: {new_schedule}")
            
            # 앱에 임시 ID와 함께 새로 생성된 실제 ID를 응답으로 보내줍니다.
            response_payload = {
                "action": "schedule_added",
                "temp_id": temp_id,
                "id": new_schedule['id'],
                "time": new_schedule['time'],
                "amount": new_schedule['amount']
            }
            next_schedule_id += 1

        elif action == 'delete_schedule':
            # 특정 ID의 스케줄을 삭제합니다.
            id_to_delete = payload.get('id')
            schedules = [s for s in schedules if s.get('id') != id_to_delete]
            print(f"🗑️ 스케줄 삭제됨 (ID: {id_to_delete})")
            response_payload = {"action": "schedule_deleted", "id": id_to_delete, "status": "success"}

        elif action == 'update_schedule':
            # 특정 ID의 스케줄 정보를 업데이트합니다.
            id_to_update = payload.get('id')
            for schedule in schedules:
                if schedule.get('id') == id_to_update:
                    schedule['time'] = payload.get('time', schedule['time'])
                    schedule['amount'] = payload.get('amount', schedule['amount'])
                    schedule['enabled'] = payload.get('enabled', schedule['enabled'])
                    print(f"🔄 스케줄 업데이트됨: {schedule}")
                    response_payload = {"action": "schedule_updated", "status": "success", "schedule": schedule}
                    break
        
        elif action == 'manual_feed':
            # 앱에서 수동으로 급식을 요청할 때 처리합니다.
            amount_to_feed = payload.get('amount', 0)
            if food_amount_grams >= amount_to_feed:
                food_amount_grams -= amount_to_feed
                last_feed_time = time.strftime('%Y-%m-%d %H:%M:%S')
                print(f"🍖 수동 급식: {amount_to_feed}g, 남은 양: {food_amount_grams}g")
                response_payload = {"action": "manual_feed_response", "status": "success", "food_remaining": food_amount_grams}
            else:
                print(f"⚠️ 사료 부족! 요청: {amount_to_feed}g, 현재: {food_amount_grams}g")
                response_payload = {"action": "manual_feed_response", "status": "error", "message": "사료가 부족합니다."}

        else:
            # 알 수 없는 action이 들어왔을 경우
            print(f"❓ 알 수 없는 액션: {action}")
            response_payload = {"action": "error", "message": "Unknown action"}

        # 처리 결과를 RESPONSE_TOPIC으로 발행합니다.
        client.publish(RESPONSE_TOPIC, json.dumps(response_payload), qos=1)
        print(f"📢 응답 발송 [토픽: {RESPONSE_TOPIC}]")
        print(f"   내용: {response_payload}")

    except json.JSONDecodeError:
        print("🚨 에러: 수신된 메시지가 올바른 JSON 형식이 아닙니다.")
    except Exception as e:
        print(f"🚨 처리 중 에러 발생: {e}")


def publish_status_periodically(client):
    """10초마다 기기의 현재 상태를 STATUS_TOPIC으로 발행하는 함수 (별도 스레드에서 실행)"""
    while True:
        try:
            # 현재 상태를 담은 페이로드 생성
            status_payload = {
                "timestamp": time.time(),
                "food_level_grams": round(food_amount_grams, 2),
                "last_feed_time": last_feed_time,
                "device_status": "online",
                "active_schedules_count": len([s for s in schedules if s.get('enabled')])
            }
            
            # 상태 정보를 JSON으로 변환하여 발행
            client.publish(STATUS_TOPIC, json.dumps(status_payload), qos=1, retain=False)
            print(f"\n📡 상태 업데이트 발송 [토픽: {STATUS_TOPIC}]")
            print(f"   내용: {status_payload}")

        except Exception as e:
            print(f"🚨 상태 업데이트 중 에러 발생: {e}")
        
        # 10초 대기
        time.sleep(10)


def main():
    """메인 함수: MQTT 클라이언트를 설정하고 실행합니다."""
    # MQTT 클라이언트 인스턴스 생성
    client = paho.Client(client_id=f"test_server_{random.randint(0, 1000)}", protocol=paho.MQTTv5)
    
    # 콜백 함수 할당
    client.on_connect = on_connect
    client.on_message = on_message

    # TLS/SSL 보안 연결 설정
    client.tls_set(tls_version=mqtt.client.ssl.PROTOCOL_TLS)
    
    # 사용자 이름과 비밀번호 설정
    client.username_pw_set(USERNAME, PASSWORD)

    # LWT(Last Will and Testament) 설정: 클라이언트 연결이 비정상적으로 끊겼을 때 브로커가 발행할 메시지
    lwt_payload = json.dumps({"device_status": "offline", "reason": "connection_lost"})
    client.will_set(STATUS_TOPIC, payload=lwt_payload, qos=1, retain=True)

    print("🚀 MQTT 테스트 서버를 시작합니다...")
    print(f"브로커에 연결 시도 중: {BROKER_HOST}:{BROKER_PORT}")
    
    try:
        # 브로커에 연결
        client.connect(BROKER_HOST, BROKER_PORT)
    except Exception as e:
        print(f"❌ 브로커 연결 실패: {e}")
        return

    # 주기적으로 상태를 발행하는 함수를 별도의 스레드에서 실행
    status_thread = threading.Thread(target=publish_status_periodically, args=(client,), daemon=True)
    status_thread.start()

    try:
        # 메시지를 수신하고 콜백을 처리하기 위해 루프를 계속 실행
        client.loop_forever()
    except KeyboardInterrupt:
        print("\n🛑 사용자에 의해 서버가 중지되었습니다. 정리 중...")
    finally:
        # 정상 종료 시 오프라인 상태 메시지 발행
        client.publish(STATUS_TOPIC, json.dumps({"device_status": "offline", "reason": "shutdown"}), qos=1, retain=True)
        client.disconnect()
        print("👋 연결이 종료되었습니다.")

if __name__ == '__main__':
    main()
