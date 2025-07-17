import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        '프로필 페이지',
        style: TextStyle(
          fontSize: 18,
          fontFamily: 'Pretendard Variable',
          color: Color(0xFF313131),
        ),
      ),
    );
  }
}
