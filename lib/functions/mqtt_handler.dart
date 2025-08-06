// lib/mqtt_handler.dart

import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:io';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'database_helper.dart'; // 1. DatabaseHelper 파일 import
import 'schedule_model.dart'; // Schedule 모델 import 추가 (parseData['id']에서 Schedule 모델의 id와 충돌 방지 및 명확화)

typedef ScheduleConfirmCallback = void Function(String? tempId, int newId, String time, int amount);

class MqttHandler with ChangeNotifier {
  final ValueNotifier<Map<String, dynamic>> data = ValueNotifier<Map<String, dynamic>>({});
  late MqttServerClient client;
  final dbHelper = DatabaseHelper(); // 2. DatabaseHelper 인스턴스 생성

  // 이 위치로 옮겨야 합니다! (MqttHandler 클래스의 멤버 변수로 선언)
  ScheduleConfirmCallback? onScheduleConfirmed;


  Future<Object> connect() async {
    // --- 접속 정보 ---
    const String server = '58870451efe34c9f83dece69cbf72f38.s1.eu.hivemq.cloud';
    const String username = 'feeder01';
    const String password = 'Zxasqwgg248~';
    const int port = 8883;
    const String statusTopic = 'feeder/ESP_FEEDER_01/status'; // 기존 상태 토픽
    const String responseTopic = 'feeder/ESP_FEEDER_01/response'; // **새로운 응답 토픽**
    // ------------------

    client = MqttServerClient.withPort(server, 'flutter_client_${DateTime.now().millisecondsSinceEpoch}', port);
    client.logging(on: true);
    client.secure = true;
    client.securityContext = SecurityContext.defaultContext;
    client.keepAlivePeriod = 20;
    client.onDisconnected = onDisconnected;
    client.onConnected = onConnected;
    client.onSubscribed = onSubscribed;

    final connMess = MqttConnectMessage()
        .withClientIdentifier(client.clientIdentifier)
        .startClean()
        .authenticateAs(username, password);
    client.connectionMessage = connMess;

    try {
      await client.connect();
    } catch (e) {
      print('EXAMPLE::client exception - $e');
      client.disconnect();
    }

    if (client.connectionStatus!.state == MqttConnectionState.connected) {
      print('EXAMPLE::MQTT client connected');

      // 기존 상태 토픽 구독
      client.subscribe(statusTopic, MqttQos.atLeastOnce);
      // **새로운 응답 토픽 구독**
      client.subscribe(responseTopic, MqttQos.atLeastOnce);


      client.updates!.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
        final recMess = c![0].payload as MqttPublishMessage;
        final payloadString = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
        final Map<String, dynamic> parsedData = jsonDecode(payloadString);
        final String topic = c[0].topic; // 수신된 메시지의 토픽

        print('EXAMPLE::Received message: $parsedData from topic: $topic');

        // 상태 토픽(`statusTopic`)에서 온 메시지 처리
        if (topic == statusTopic) {
          data.value = parsedData; // 실시간 잔량 등 업데이트
          notifyListeners(); // UI에 변경 알림

          // 급식 기록 데이터베이스에 저장
          dbHelper.insertHistory(parsedData);
        }
        // 응답 토픽(`responseTopic`)에서 온 메시지 처리
        else if (topic == responseTopic) {
          final action = parsedData['action'];
          if (action == 'schedule_added') { // ESP32가 스케줄 추가 확인을 보낸 경우
            final String? tempId = parsedData['temp_id']; // 앱에서 보낸 임시 ID
            final int? newId = parsedData['id']; // ESP32가 할당한 실제 ID
            final String? time = parsedData['time'];
            final int? amount = parsedData['amount'];

            if (newId != null && time != null && amount != null) {
              // 콜백을 통해 StatusScreen에 새 ID 정보를 전달
              onScheduleConfirmed?.call(tempId, newId, time, amount);
            }
          }
          // 여기에 다른 응답 액션(예: "schedule_updated_confirm", "schedule_deleted_confirm")을 처리할 수 있습니다.
        }
      });
    } else {
      print('EXAMPLE::ERROR MQTT client connection failed - disconnecting, status is ${client.connectionStatus}');
      client.disconnect();
    }

    return client;
  }

  void onSubscribed(String topic) {
    print('EXAMPLE::Subscribed to the $topic topic');
  }

  void onDisconnected() {
    print('EXAMPLE::OnDisconnected client callback - Client disconnection');
  }

  void onConnected() {
    print('EXAMPLE::OnConnected client callback - Client connection was successful');
  }
}