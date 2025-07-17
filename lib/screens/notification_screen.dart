import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        '알림 페이지',
        style: TextStyle(
          fontSize: 18,
          fontFamily: 'Pretendard Variable',
          color: Color(0xFF313131),
        ),
      ),
    );
  }
}
