// lib/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../functions/database_helper.dart';
import '../functions/mqtt_handler.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showClearDataConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
          title: const Text('기록 전체 삭제', style: TextStyle(fontFamily: 'Pretendard', fontWeight: FontWeight.w600)),
          content: const Text('모든 알림 기록을 정말로 삭제하시겠습니까?\n이 작업은 되돌릴 수 없습니다.', style: TextStyle(fontFamily: 'Pretendard')),
          actionsPadding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          actions: <Widget>[
            TextButton(
              child: const Text('취소', style: TextStyle(fontFamily: 'Pretendard', color: Color(0xFF9D9D9D))),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('삭제', style: TextStyle(fontFamily: 'Pretendard', color: Colors.red, fontWeight: FontWeight.w600)),
              onPressed: () async {
                // 1. DB에서 모든 기록 삭제
                await DatabaseHelper().clearAllHistory();

                // 2. 다른 화면들에 데이터가 변경되었다는 신호 보내기
                MqttHandler().historyUpdated.value = !MqttHandler().historyUpdated.value;

                // 3. 다이얼로그 닫기
                Navigator.of(dialogContext).pop();

                // 4. 사용자에게 확인 메시지 표시
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('모든 알림 기록이 삭제되었습니다.')),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6), // Overall screen background
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 21.0),
        children: [
          const SizedBox(height: 95),
          // User Name Card
          _buildProfileCard(
            context,
            children: [
              const Text(
                '박상현님', // 'Sanghyeon Park' in Korean
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Pretendard',
                  color: Color(0xFF000000),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Legal Information Card
          _buildProfileCard(
            context,
            verticalPadding: 12.0,
            horizontalPadding: 14.0,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 8.0,
                ),
                child: const Text(
                  '법적 정보', // 'Legal Information' in Korean
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Pretendard',
                    color: Color(0xFF000000),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 8.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '이용 약관', // 'Terms of Service' in Korean
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Pretendard',
                        color: Color(0xFF6C6C6C),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SvgPicture.asset(
                      'assets/icons/arrow_right.svg',
                      height: 16,
                      colorFilter: ColorFilter.mode(
                        Color(0xFF6C6C6C),
                        BlendMode.srcIn,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),

          // [추가] 알림 기록 삭제를 위한 텍스트 버튼
          Center(
            child: TextButton(
              onPressed: () => _showClearDataConfirmationDialog(context),
              child: const Text(
                '알림 기록 전체 삭제',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  color: Colors.red,
                  fontSize: 16,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.red,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context, {
    required List<Widget> children,
    double verticalPadding = 20.0,
    double horizontalPadding = 24.0,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: verticalPadding,
        horizontal: horizontalPadding,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF), // White background for the card
        borderRadius: BorderRadius.circular(30.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
