// lib/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../functions/database_helper.dart';
import '../functions/mqtt_handler.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // 알림 기록 삭제 확인 다이얼로그를 보여주는 함수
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
                await DatabaseHelper().clearAllHistory();
                MqttHandler().historyUpdated.value = !MqttHandler().historyUpdated.value;
                Navigator.of(dialogContext).pop();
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
      backgroundColor: const Color(0xFFF6F6F6),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 21.0),
        children: [
          const SizedBox(height: 95),
          // User Name Card
          _buildProfileCard(
            context,
            children: [
              const Text(
                '박상현님',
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

          // '반려동물' Card
          _buildProfileCard(
            context,
            verticalPadding: 12.0,
            horizontalPadding: 14.0,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                child: Text(
                  '반려동물',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Pretendard',
                    color: Color(0xFF000000),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // [수정] '프로필 관리' 행을 InkWell로 감싸서 클릭 가능하게 만듭니다.
              InkWell(
                onTap: () {
                  print('프로필 관리 tapped');
                  // TODO: 프로필 관리 화면으로 이동하는 코드 추가
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '프로필 관리',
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
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF6C6C6C),
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // '알림' Card
          _buildProfileCard(
            context,
            verticalPadding: 12.0,
            horizontalPadding: 14.0,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                child: Text(
                  '알림',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Pretendard',
                    color: Color(0xFF000000),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // [수정] '알림 설정' 행을 InkWell로 감싸서 클릭 가능하게 만듭니다.
              InkWell(
                onTap: () {
                  print('알림 설정 tapped');
                  // TODO: 알림 설정 화면으로 이동하는 코드 추가
                  _showClearDataConfirmationDialog(context);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '알림 설정',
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
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF6C6C6C),
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                child: Text(
                  '법적 정보',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Pretendard',
                    color: Color(0xFF000000),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // [수정] '이용 약관' 행을 InkWell로 감싸서 클릭 가능하게 만듭니다.
              InkWell(
                onTap: () {
                  print('이용 약관 tapped');
                  // TODO: 이용 약관 화면으로 이동하는 코드 추가
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '이용 약관',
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
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF6C6C6C),
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
