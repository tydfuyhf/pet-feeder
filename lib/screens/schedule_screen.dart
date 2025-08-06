import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // SVG 아이콘을 사용하기 위해 필요

class ScheduleScreen extends StatelessWidget {
  final VoidCallback onBackPressed;

  const ScheduleScreen({super.key, required this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6), // Overall screen background
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 21.0),
        children: [
          const SizedBox(height: 76), // 상단 여백 (스크린샷 기준)

          // Schedule Header (Title and Add Button)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Schedule', // 'Schedule'
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: 'Pretendard',
                    color: Color(0xFF313131),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // Plus Icon (Add Schedule)
                GestureDetector(
                  onTap: () {
                    // TODO: 스케줄 추가 기능 구현 (예: 새 스케줄 추가 화면으로 이동)
                    print('Add new schedule tapped!');
                  },
                  child: const Icon(
                    Icons.add, // 더하기 아이콘
                    color: Color(0xFF9D9D9D), // 변경된 아이콘 색상
                    size: 24, // 아이콘 크기
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16), // 헤더와 첫 번째 카드 사이 여백

          // Schedule Cards
          _buildScheduleCard(
            context,
            time: '07:00',
            amount: '15g',
            onDelete: () {
              // TODO: 07:00 스케줄 삭제 기능 구현
              print('Delete 07:00 schedule');
            },
          ),
          const SizedBox(height: 16), // 카드 사이 여백
          _buildScheduleCard(
            context,
            time: '12:00',
            amount: '10g',
            onDelete: () {
              // TODO: 12:00 스케줄 삭제 기능 구현
              print('Delete 12:00 schedule');
            },
          ),
          const SizedBox(height: 16), // 카드 사이 여백
          _buildScheduleCard(
            context,
            time: '17:00',
            amount: '25g',
            onDelete: () {
              // TODO: 17:00 스케줄 삭제 기능 구현
              print('Delete 17:00 schedule');
            },
          ),
          // 여기에 더 많은 스케줄 카드를 추가할 수 있습니다.
        ],
      ),
    );
  }

  // 스케줄 카드를 빌드하는 재사용 가능한 위젯
  Widget _buildScheduleCard(
    BuildContext context, {
      required String time,
      required String amount,
      required VoidCallback onDelete,
    }) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFFFF), // 흰색 배경
      borderRadius: BorderRadius.circular(30.0), // 둥근 모서리
      boxShadow: const [
        BoxShadow(
          color: Color(0x14000000), // 그림자 색상
          blurRadius: 24, // 그림자 블러
          offset: Offset(0, 0), // 그림자 오프셋
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center, // Main Row items vertically centered
      children: [
        // 원형 아이콘/이미지
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFD9D9D9), // 회색 원
            borderRadius: BorderRadius.circular(26), // 완벽한 원
          ),
        ),
        const SizedBox(width: 12), // 원과 텍스트 사이 간격
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // Align 'amount' text to the start
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pushes time to left, delete to right
                crossAxisAlignment: CrossAxisAlignment.center, // Vertically center time and delete button
                children: [
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'Pretendard',
                      color: Color(0xFF313131),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: onDelete,
                    child: const Padding( // Ensuring tap area for "삭제"
                      padding: EdgeInsets.all(4.0),
                      child: Text(
                        '삭제',
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'Pretendard',
                          color: Color(0xFF9D9D9D),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2), // Space between the time/delete row and amount text
              Text(
                amount,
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
  );
}
}