import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // SVG 아이콘을 사용하기 위해 필요
import '../functions/database_helper.dart'; // 데이터베이스 헬퍼 import
import '../functions/schedule_model.dart'; // 스케줄 모델 import

class ScheduleScreen extends StatefulWidget {
  final VoidCallback onBackPressed;

  const ScheduleScreen({super.key, required this.onBackPressed});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<Schedule> _schedules = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    setState(() {
      _isLoading = true;
    });
    try {
      // 수정된 부분: DatabaseHelper() 및 getSchedules() 사용
      final schedules = await DatabaseHelper().getSchedules();
      setState(() {
        _schedules = schedules;
        _isLoading = false;
      });
    } catch (e) {
      // 에러 처리 (예: 사용자에게 메시지 표시)
      print('Error loading schedules: $e');
      setState(() {
        _isLoading = false;
        // Optionally, show an error message in the UI
      });
    }
  }

  Future<void> _deleteSchedule(int id) async {
    try {
      // 수정된 부분: DatabaseHelper() 사용
      await DatabaseHelper().deleteSchedule(id);
      _loadSchedules(); // 스케줄 목록 새로고침
    } catch (e) {
      // 에러 처리
      print('Error deleting schedule: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6), // Overall screen background
      body: Column( // Use Column to place header and list
        children: [
          Padding( // Header (Title and Add Button) moved into the main Column
            padding: const EdgeInsets.only(top: 76, left: 24.0, right: 24.0, bottom: 16.0),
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
                GestureDetector(
                  onTap: () {
                    // TODO: 스케줄 추가 기능 구현 (예: 새 스케줄 추가 화면으로 이동 후 _loadSchedules 호출)
                    print('Add new schedule tapped!');
                    // 예시: _addScheduleDialog(); 또는 Navigator.push(...).then((_) => _loadSchedules());
                  },
                  child: const Icon(
                    Icons.add,
                    color: Color(0xFF9D9D9D),
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          Expanded( // Make the ListView take remaining space
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _schedules.isEmpty
                    ? const Center(child: Text('등록된 스케줄이 없습니다.'))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 21.0),
                        itemCount: _schedules.length,
                        itemBuilder: (context, index) {
                          final schedule = _schedules[index];
                          return _buildScheduleCard(
                            context,
                            time: schedule.time,
                            amount: schedule.amount.toString(), // 이전에 수정한 부분 유지
                            onDelete: () {
                              if (schedule.id != null) {
                                _deleteSchedule(schedule.id!);
                              }
                            },
                          );
                        },
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 16),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(
    BuildContext context, {
    required String time,
    required String amount,
    required VoidCallback onDelete,
  }) {
    // This is the card widget from the previous step, confirmed by the user.
    return Container(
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
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFD9D9D9),
              borderRadius: BorderRadius.circular(26),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                      child: const Padding(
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
                const SizedBox(height: 2),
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
