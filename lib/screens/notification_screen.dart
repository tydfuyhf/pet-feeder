import 'package:flutter/material.dart';
import '../functions/database_helper.dart';
import '../functions/mqtt_handler.dart'; // MQTT 핸들러 import

// 알림 데이터를 담기 위한 모델 클래스
class NotificationData {
  final String petName;
  final String imagePath;
  final int leftoverAmount;
  final DateTime createdAt;

  NotificationData({
    required this.petName,
    required this.imagePath,
    required this.leftoverAmount,
    required this.createdAt,
  });
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _isLoading = true;
  final List<NotificationData> _todayNotifications = [];
  final List<NotificationData> _weekNotifications = [];

  // [추가] MqttHandler 인스턴스 생성
  final MqttHandler _mqttHandler = MqttHandler();

  @override
  void initState() {
    super.initState();
    // [추가] MqttHandler의 신호를 받으면 _loadNotifications 함수를 실행하도록 등록
    _mqttHandler.historyUpdated.addListener(_loadNotifications);
    // 화면이 처음 열릴 때 데이터 로드
    _loadNotifications();
  }

  @override
  void dispose() {
    // [추가] 화면이 사라질 때 등록을 해제하여 메모리 누수 방지
    _mqttHandler.historyUpdated.removeListener(_loadNotifications);
    super.dispose();
  }

  // [수정] 비어있던 함수 내용을 복원합니다.
  Future<void> _loadNotifications() async {
    if (!mounted) return;
    setState(() { _isLoading = true; });

    final dbHelper = DatabaseHelper();
    final historyData = await dbHelper.getHistoryForNotifications();

    final List<NotificationData> allNotifications = [];
    for (var item in historyData) {
      final scheduled = item['scheduledAmount'] as int;
      final dispensed = item['dispensedAmount'] as double;
      final leftover = scheduled - dispensed;

      if (leftover > 0) {
        allNotifications.add(
            NotificationData(
              petName: '루이',
              imagePath: 'assets/images/cat_image_1.png',
              leftoverAmount: leftover.round(),
              createdAt: DateTime.parse(item['createdAt'] as String),
            )
        );
      }
    }

    _todayNotifications.clear();
    _weekNotifications.clear();
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final sevenDaysAgo = now.subtract(const Duration(days: 7));

    for (var notif in allNotifications) {
      if (notif.createdAt.isAfter(todayStart)) {
        _todayNotifications.add(notif);
      } else if (notif.createdAt.isAfter(sevenDaysAgo)) {
        _weekNotifications.add(notif);
      }
    }

    if (mounted) {
      setState(() { _isLoading = false; });
    }
  }

  // [수정] 비어있던 함수 내용을 복원합니다.
  String _formatTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) return '방금 전';
    if (difference.inHours < 1) return '${difference.inMinutes}분 전';
    if (difference.inDays < 1) return '${difference.inHours}시간 전';
    return '${difference.inDays}일 전';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      // [수정] 비어있던 UI 로직을 복원합니다.
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadNotifications,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 21.0, vertical: 10.0),
          children: [
            const SizedBox(height: 52),
            if (_todayNotifications.isNotEmpty) ...[
              const Text(
                '오늘',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Pretendard',
                  color: Color(0xFF9D9D9D),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 13),
              ..._todayNotifications.map((notif) => _buildNotificationCard(
                context,
                notif.imagePath,
                notif.petName,
                '급식을 ${notif.leftoverAmount}g 남겼어요.',
                _formatTimeAgo(notif.createdAt),
              )).toList(),
              const SizedBox(height: 52),
            ],
            if (_weekNotifications.isNotEmpty) ...[
              const Text(
                '최근 7일',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Pretendard',
                  color: Color(0xFF9D9D9D),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 13),
              ..._weekNotifications.map((notif) => _buildNotificationCard(
                context,
                notif.imagePath,
                notif.petName,
                '급식을 ${notif.leftoverAmount}g 남겼어요.',
                _formatTimeAgo(notif.createdAt),
              )).toList(),
            ],
            if (_todayNotifications.isEmpty && _weekNotifications.isEmpty)
              Center(
                heightFactor: 10,
                child: Text(
                  '남은 급식 알림이 없습니다.',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // [수정] 비어있던 함수 내용을 복원합니다.
  Widget _buildNotificationCard(
      BuildContext context,
      String imagePath,
      String name,
      String message,
      String time,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(30.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 24,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundImage: AssetImage(imagePath),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'Pretendard',
                          color: Color(0xFF313131),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 13,
                          fontFamily: 'Pretendard',
                          color: Color(0xFF9D9D9D),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'Pretendard',
                      color: Color(0xFF313131),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
