import 'package:flutter/material.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import '../widgets/floating_nav_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'schedule_screen.dart';
import '../functions/database_helper.dart'; // 데이터베이스 헬퍼 import
import '../functions/schedule_model.dart';  // 스케줄 모델 import
import '../functions/mqtt_handler.dart';    // MQTT 핸들러 import

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 1;
  bool _showScheduleScreen = false;

  // [추가] 홈 화면에 표시될 데이터 상태 변수
  String _nextFeedTime = '--:--';
  int _totalDailyAmount = 0;
  final MqttHandler _mqttHandler = MqttHandler();

  @override
  void initState() {
    super.initState();
    // MQTT 핸들러의 스케줄 업데이트 알림을 구독하여 데이터 새로고침
    _mqttHandler.schedulesUpdated.addListener(_updateDashboardData);
    // 위젯이 처음 생성될 때 데이터 로드
    _updateDashboardData();
  }

  @override
  void dispose() {
    // 위젯이 사라질 때 리스너를 제거하여 메모리 누수 방지
    _mqttHandler.schedulesUpdated.removeListener(_updateDashboardData);
    super.dispose();
  }

  // [추가] 대시보드 데이터를 계산하고 업데이트하는 함수
  Future<void> _updateDashboardData() async {
    final List<Schedule> schedules = await DatabaseHelper().getSchedules();
    if (!mounted) return; // 위젯이 화면에 없으면 중단

    // 1. 하루 총 급식량 계산
    final int totalAmount = schedules.fold(0, (sum, item) => sum + item.amount);

    // 2. 다음 급식 시간 계산
    String nextTime = '--:--';
    if (schedules.isNotEmpty) {
      final now = TimeOfDay.now();
      Schedule? nextSchedule;

      // 현재 시간 이후의 가장 빠른 스케줄 찾기
      for (final schedule in schedules) {
        final scheduleTime = TimeOfDay(
          hour: int.parse(schedule.time.split(':')[0]),
          minute: int.parse(schedule.time.split(':')[1]),
        );
        // double 변환을 통해 시간 비교
        final nowInMinutes = now.hour * 60.0 + now.minute;
        final scheduleInMinutes = scheduleTime.hour * 60.0 + scheduleTime.minute;

        if (scheduleInMinutes > nowInMinutes) {
          nextSchedule = schedule;
          break;
        }
      }

      // 만약 오늘 남은 스케줄이 없다면, 내일 첫 스케줄이 다음 급식 시간
      nextSchedule ??= schedules.first;
      nextTime = nextSchedule.time;
    }

    // 계산된 값으로 상태 업데이트
    setState(() {
      _totalDailyAmount = totalAmount;
      _nextFeedTime = nextTime;
    });
  }

  void _toggleScheduleScreenVisibility(bool show) {
    setState(() {
      _showScheduleScreen = show;
    });
    // 스케줄 화면에서 돌아왔을 때 데이터를 새로고침
    if (!show) {
      _updateDashboardData();
    }
  }

  late final List<Widget> _pages = [
    const NotificationScreen(),
    // [수정] HomeContentPage에 계산된 데이터 전달
    HomeContentPage(
      onShowFeedingInfo: () => _toggleScheduleScreenVisibility(true),
      nextFeedTime: _nextFeedTime,
      totalDailyAmount: _totalDailyAmount,
    ),
    const ProfileScreen(),
  ];

  Widget _buildBody() {
    if (_selectedIndex == 1 && _showScheduleScreen) {
      return ScheduleScreen(onBackPressed: () => _toggleScheduleScreenVisibility(false));
    }
    // [수정] IndexedStack을 사용하여 페이지 상태를 유지하고,
    // 홈 화면으로 돌아올 때마다 _pages가 새로 생성되지 않도록 수정
    return IndexedStack(
      index: _selectedIndex,
      children: [
        const NotificationScreen(),
        HomeContentPage(
          onShowFeedingInfo: () => _toggleScheduleScreenVisibility(true),
          nextFeedTime: _nextFeedTime,
          totalDailyAmount: _totalDailyAmount,
        ),
        const ProfileScreen(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildBody(),
          ),
          Positioned(
            left: 21,
            right: 21,
            bottom: 34,
            child: FloatingNavBar(
              currentIndex: _selectedIndex,
              onItemTapped: (index) {
                setState(() {
                  if (index == 1) {
                    if (_showScheduleScreen) {
                      _toggleScheduleScreenVisibility(false);
                    }
                  } else {
                    _showScheduleScreen = false;
                  }
                  _selectedIndex = index;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

// [수정] HomeContentPage가 데이터를 받도록 수정
class HomeContentPage extends StatelessWidget {
  final VoidCallback onShowFeedingInfo;
  final String nextFeedTime;
  final int totalDailyAmount;

  const HomeContentPage({
    super.key,
    required this.onShowFeedingInfo,
    required this.nextFeedTime,
    required this.totalDailyAmount,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 246, bottom: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Untitled 1',
                  style: TextStyle(
                    color: Color(0xFF9D9D9D),
                    fontSize: 14,
                    fontFamily: 'Pretendard',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      '루이',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 24,
                        fontFamily: 'Pretendard',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: SvgPicture.asset('assets/icons/arrow_down.svg'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 21),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onShowFeedingInfo,
                        // [수정] '다음 급식 시간' 카드에 데이터 표시
                        child: _InfoCard(title: '다음 급식 시간', value: nextFeedTime),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: onShowFeedingInfo,
                        // [수정] '하루 급식량' 카드에 데이터 표시
                        child: _InfoCard(title: '하루 급식량', value: '${totalDailyAmount}g'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const _InfoCard(title: '남긴 양', value: ''),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;

  const _InfoCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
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
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF9D9D9D),
                  height: 1.5,
                ),
              ),
              SvgPicture.asset(
                'assets/icons/arrow_right.svg',
                width: 16,
                height: 16,
                colorFilter: ColorFilter.mode(const Color(0xFF9D9D9D), BlendMode.srcIn),
              ),
            ],
          ),
          if (value.isNotEmpty) ...[
            const SizedBox(height: 66),
            Text(
              value,
              style: const TextStyle(
                fontSize: 36,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: Colors.black,
                height: 1.1667,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
