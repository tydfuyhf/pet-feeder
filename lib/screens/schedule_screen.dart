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

  @override
  void initState() {
    super.initState();
    _mqttHandler.schedulesUpdated.addListener(_loadSchedulesFromDb);

    // [수정] 초기 로딩 로직 변경
    _initialLoad();
  }

  @override
  void dispose() {
    _mqttHandler.schedulesUpdated.removeListener(_loadSchedulesFromDb);
    super.dispose();
  }

  // [추가] 초기 데이터 로드를 위한 새로운 함수
  Future<void> _initialLoad() async {
    // 1. 먼저 로컬 DB에서 데이터를 불러와 화면에 즉시 표시합니다.
    await _loadSchedulesFromDb();
    // 2. 그 다음, 백그라운드에서 서버에 최신 데이터를 요청합니다.
    _requestSchedulesFromServer();
  }

  Future<void> _loadSchedulesFromDb() async {
    if (!mounted) return;
    // 이 함수가 호출될 때만 로딩 인디케이터를 보여줍니다.
    setState(() {
      _isLoading = true;
    });
    try {
      final schedules = await DatabaseHelper().getSchedules();
      if (mounted) {
        setState(() {
          _schedules = schedules;
          _isLoading = false; // 데이터 로드가 끝나면 로딩 상태 해제
        });
      }
    } catch (e) {
      print('Error loading schedules from DB: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // [수정] 서버 요청 함수에서 로딩 상태를 직접 제어하지 않도록 변경
  void _requestSchedulesFromServer() {
    // 이 함수는 단순히 서버에 명령을 보내는 역할만 합니다.
    // UI 로딩 상태는 _loadSchedulesFromDb 함수가 관리합니다.
    _mqttHandler.publishCommand('get_schedules', {});
  }

  Future<void> _deleteSchedule(int id) async {
    print('서버에 스케줄 삭제 요청 (ID: $id)');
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
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
              child: const Text('취소', style: TextStyle(fontFamily: 'Pretendard', color: Color(0xFF9D9D9D),)),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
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
          onSave: (time, amount) {
            _mqttHandler.publishCommand('add_schedule', {
              'temp_id': 'flutter_${DateTime.now().millisecondsSinceEpoch}',
              'time': time,
              'amount': amount,
            });
            Navigator.pop(context);
          },
        );
      },
    );
  }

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
          onSave: (time, amount) {
            _mqttHandler.publishCommand('update_schedule', {
              'id': scheduleToEdit.id,
              'time': time,
              'amount': amount,
            });
            Navigator.pop(context);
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
