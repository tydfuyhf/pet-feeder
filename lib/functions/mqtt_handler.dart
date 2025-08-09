// lib/functions/mqtt_handler.dart (수정된 코드)

import 'package:flutter/foundation.dart'; // 올바른 경로
import 'dart:convert';
import 'dart:io';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'database_helper.dart';
import 'schedule_model.dart';
import 'dart:async';

typedef ScheduleConfirmCallback = void Function(String? tempId, int newId, String time, int amount);

class MqttHandler with ChangeNotifier {
  static final MqttHandler _instance = MqttHandler._internal();
  factory MqttHandler() {
    return _instance;
  }
  MqttHandler._internal();

  MqttServerClient? client;
  final dbHelper = DatabaseHelper();

  final ValueNotifier<bool> schedulesUpdated = ValueNotifier<bool>(false);
  final ValueNotifier<bool> historyUpdated = ValueNotifier<bool>(false);

  ScheduleConfirmCallback? onScheduleConfirmed;

  static const String statusTopic = 'feeder/ESP_FEEDER_01/status';
  static const String responseTopic = 'feeder/ESP_FEEDER_01/response';
  static const String commandTopic = 'feeder/ESP_FEEDER_01/command';

  Future<void> connect() async {
    if (client != null &&
        (client!.connectionStatus!.state == MqttConnectionState.connected ||
            client!.connectionStatus!.state == MqttConnectionState.connecting)) {
      print('MQTT client is already connected or connecting.');
      return;
    }

    const String server = '58870451efe34c9f83dece69cbf72f38.s1.eu.hivemq.cloud';
    const String username = 'feeder01';
    const String password = 'Zxasqwgg248~';
    const int port = 8883;

    client = MqttServerClient.withPort(server, 'flutter_client_${DateTime.now().millisecondsSinceEpoch}', port);
    client!.logging(on: true);
    client!.secure = true;
    client!.securityContext = SecurityContext.defaultContext;
    client!.keepAlivePeriod = 20;
    client!.onDisconnected = onDisconnected;
    client!.onConnected = onConnected;
    client!.onSubscribed = onSubscribed;

    final connMess = MqttConnectMessage()
        .withClientIdentifier(client!.clientIdentifier)
        .startClean()
        .authenticateAs(username, password);
    client!.connectionMessage = connMess;

    try {
      await client!.connect();
    } catch (e) {
      print('EXAMPLE::client exception - $e');
      client!.disconnect();
    }

    if (client!.connectionStatus!.state == MqttConnectionState.connected) {
      print('EXAMPLE::MQTT client connected');

      client!.subscribe(statusTopic, MqttQos.atLeastOnce);
      client!.subscribe(responseTopic, MqttQos.atLeastOnce);

      client!.updates!.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
        final recMess = c![0].payload as MqttPublishMessage;
        final payloadString = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
        final Map<String, dynamic> parsedData = jsonDecode(payloadString);
        final String topic = c[0].topic;

        print('EXAMPLE::Received message: $parsedData from topic: $topic');

        if (topic == statusTopic) {
          dbHelper.insertHistory(parsedData).then((_) {
            historyUpdated.value = !historyUpdated.value;
            print('History updated signal sent.');
          });
        }
        else if (topic == responseTopic) {
          final action = parsedData['action'];
          if (action == 'schedules_list') {
            final List<dynamic> scheduleMaps = parsedData['schedules'];
            final List<Schedule> schedules = scheduleMaps
                .map((map) => Schedule.fromMap(map as Map<String, dynamic>))
                .toList();

            dbHelper.syncSchedules(schedules).then((_) {
              print('Database synced with server schedules.');
              schedulesUpdated.value = !schedulesUpdated.value;
            });
          }
        }
      });
    } else {
      print('EXAMPLE::ERROR MQTT client connection failed');
      client!.disconnect();
    }
  }

  void publishCommand(String action, Map<String, dynamic> payload) {
    if (client == null || client!.connectionStatus?.state != MqttConnectionState.connected) {
      print('Error: MQTT client is not connected. Attempting to connect and retry...');
      connect().then((_) {
        Future.delayed(const Duration(seconds: 2), () {
          publishCommand(action, payload);
        });
      });
      return;
    }

    final commandPayload = {'action': action, ...payload};
    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonEncode(commandPayload));
    client!.publishMessage(commandTopic, MqttQos.atLeastOnce, builder.payload!);
    print('Published to $commandTopic: ${jsonEncode(commandPayload)}');
  }

  void onSubscribed(String topic) {
    print('EXAMPLE::Subscribed to the $topic topic');
  }

  void onDisconnected() {
    print('EXAMPLE::OnDisconnected client callback - Client disconnection');
    client = null;
  }

  void onConnected() {
    print('EXAMPLE::OnConnected client callback - Client connection was successful');
    print('Requesting initial schedule list...');
    publishCommand('get_schedules', {});
  }
}
