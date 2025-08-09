// lib/screens/home_screen.dart (수정된 코드)

import 'package:flutter/material.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import '../widgets/floating_nav_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'schedule_screen.dart';
import '../functions/database_helper.dart';
import '../functions/schedule_model.dart';
import '../functions/mqtt_handler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 1;
  bool _showScheduleScreen = false;

  String _nextFeedTime = '--:--';
  int _totalDailyAmount = 0;
  final MqttHandler _mqttHandler = MqttHandler();

  @override
  void initState() {
    super.initState();

    // HomeScreen이 시작될 때 MQTT 연결을 시도합니다.
    _mqttHandler.connect();

    _mqttHandler.schedulesUpdated.addListener(_updateDashboardData);
    _updateDashboardData();
  }

  @override
  void dispose() {
    _mqttHandler.schedulesUpdated.removeListener(_updateDashboardData);
    super.dispose();
  }

  Future<void> _updateDashboardData() async {
    final List<Schedule> schedules = await DatabaseHelper().getSchedules();
    if (!mounted) return;

    final int totalAmount = schedules.fold(0, (sum, item) => sum + item.amount);

    String nextTime = '--:--';
    if (schedules.isNotEmpty) {
      final now = TimeOfDay.now();
      Schedule? nextSchedule;

      for (final schedule in schedules) {
        final scheduleTime = TimeOfDay(
          hour: int.parse(schedule.time.split(':')[0]),
          minute: int.parse(schedule.time.split(':')[1]),
        );
        final nowInMinutes = now.hour * 60.0 + now.minute;
        final scheduleInMinutes = scheduleTime.hour * 60.0 + scheduleTime.minute;

        if (scheduleInMinutes > nowInMinutes) {
          nextSchedule = schedule;
          break;
        }
      }
      nextSchedule ??= schedules.first;
      nextTime = nextSchedule.time;
    }

    setState(() {
      _totalDailyAmount = totalAmount;
      _nextFeedTime = nextTime;
    });
  }

  void _toggleScheduleScreenVisibility(bool show) {
    setState(() {
      _showScheduleScreen = show;
    });
    if (!show) {
      _updateDashboardData();
    }
  }

  Widget _buildBody() {
    if (_selectedIndex == 1 && _showScheduleScreen) {
      return ScheduleScreen(onBackPressed: () => _toggleScheduleScreenVisibility(false));
    }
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
                        child: _InfoCard(title: '다음 급식 시간', value: nextFeedTime),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: onShowFeedingInfo,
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
