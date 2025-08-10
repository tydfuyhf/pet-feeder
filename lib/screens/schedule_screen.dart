// lib/screens/schedule_screen.dart

import 'package:flutter/material.dart';
import '../functions/database_helper.dart';
import '../functions/schedule_model.dart';
import '../functions/mqtt_handler.dart';
import '../widgets/add_schedule_panel.dart';

class ScheduleScreen extends StatefulWidget {
  final VoidCallback onBackPressed;

  const ScheduleScreen({super.key, required this.onBackPressed});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<Schedule> _schedules = [];
  bool _isLoading = true;
  final MqttHandler _mqttHandler = MqttHandler();
  final dbHelper = DatabaseHelper(); // DB 헬퍼 인스턴스화

  @override
  void initState() {
    super.initState();
    // [수정] 서버로부터 전체 목록을 받았을 때만 DB를 다시 읽도록 리스너 유지
    _mqttHandler.schedulesUpdated.addListener(_loadSchedulesFromDb);
    _initialLoad();
  }

  @override
  void dispose() {
    _mqttHandler.schedulesUpdated.removeListener(_loadSchedulesFromDb);
    super.dispose();
  }

  Future<void> _initialLoad() async {
    await _loadSchedulesFromDb();
    // 앱 시작 시 한 번만 서버에 목록 요청
    _mqttHandler.publishCommand('get_schedules', {});
  }

  Future<void> _loadSchedulesFromDb() async {
    if (!mounted) return;
    setState(() { _isLoading = true; });
    try {
      final schedules = await dbHelper.getSchedules();
      if (mounted) {
        setState(() {
          _schedules = schedules;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading schedules from DB: $e');
      if (mounted) { setState(() { _isLoading = false; }); }
    }
  }

  // [수정] 삭제 함수 (낙관적 UI)
  Future<void> _deleteSchedule(int id) async {
    // 1. UI에서 즉시 제거
    setState(() {
      _schedules.removeWhere((s) => s.id == id);
    });
    // 2. 로컬 DB에서 삭제
    await dbHelper.deleteSchedule(id);
    // 3. 백그라운드에서 서버에 명령 전송
    _mqttHandler.publishCommand('delete_schedule', {'id': id});
  }

  void _showDeleteConfirmationDialog(int id) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
          title: const Text('스케쥴 삭제', style: TextStyle(fontSize: 18, fontFamily: 'Pretendard', fontWeight: FontWeight.w600)),
          content: const Text('이 스케줄을 정말로 삭제하시겠습니까?', style: TextStyle(fontFamily: 'Pretendard')),
          actions: <Widget>[
            TextButton(
              child: const Text('취소', style: TextStyle(fontFamily: 'Pretendard', color: Color(0xFF9D9D9D),)),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('삭제', style: TextStyle(fontFamily: 'Pretendard', color: Color(0xFF313131), fontWeight: FontWeight.w600)),
              onPressed: () {
                _deleteSchedule(id);
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // [수정] 추가 패널 (낙관적 UI)
  void _showAddSchedulePanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.0)),
      ),
      builder: (context) {
        return AddSchedulePanel(
          onSave: (time, amount) async {
            Navigator.pop(context); // 패널 먼저 닫기
            final newScheduleData = Schedule(time: time, amount: amount);
            // 1. 로컬 DB에 먼저 추가하고, ID가 부여된 객체를 돌려받음
            final savedSchedule = await dbHelper.insertSchedule(newScheduleData);
            // 2. UI에 즉시 추가
            setState(() {
              _schedules.add(savedSchedule);
              _schedules.sort((a, b) => a.time.compareTo(b.time)); // 시간순 정렬
            });
            // 3. 백그라운드에서 서버에 명령 전송
            _mqttHandler.publishCommand('set_schedule', {
              'temp_id': 'flutter_${savedSchedule.id}', // 임시 ID로 로컬 DB ID 사용
              'time': time,
              'amount': amount,
            });
          },
        );
      },
    );
  }

  // [수정] 수정 패널 (낙관적 UI)
  void _showEditSchedulePanel(Schedule scheduleToEdit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.0)),
      ),
      builder: (context) {
        return AddSchedulePanel(
          existingSchedule: scheduleToEdit,
          onSave: (time, amount) async {
            Navigator.pop(context);
            final updatedScheduleData = Schedule(id: scheduleToEdit.id, time: time, amount: amount);
            // 1. 로컬 DB 수정
            await dbHelper.updateSchedule(updatedScheduleData);
            // 2. UI에서 해당 항목 찾아 즉시 수정
            setState(() {
              final index = _schedules.indexWhere((s) => s.id == scheduleToEdit.id);
              if (index != -1) {
                _schedules[index] = updatedScheduleData;
                _schedules.sort((a, b) => a.time.compareTo(b.time)); // 시간순 정렬
              }
            });
            // 3. 백그라운드에서 서버에 명령 전송
            _mqttHandler.publishCommand('set_schedule', {
              'id': scheduleToEdit.id,
              'time': time,
              'amount': amount,
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 76, left: 45.0, right: 45.0, bottom: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Schedule',
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: 'Pretendard',
                    color: Color(0xFF313131),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                GestureDetector(
                  onTap: _showAddSchedulePanel,
                  child: const Icon(
                    Icons.add,
                    color: Color(0xFF9D9D9D),
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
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
                  context: context,
                  schedule: schedule,
                  onDelete: () {
                    if (schedule.id != null) {
                      _showDeleteConfirmationDialog(schedule.id!);
                    }
                  },
                  onTap: () {
                    _showEditSchedulePanel(schedule);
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

  Widget _buildScheduleCard({
    required BuildContext context,
    required Schedule schedule,
    required VoidCallback onDelete,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30.0),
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
                        schedule.time,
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
                  Text(
                    '${schedule.amount}g',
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
