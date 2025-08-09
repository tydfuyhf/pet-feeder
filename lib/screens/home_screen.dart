import 'package:flutter/material.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import '../widgets/floating_nav_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'schedule_screen.dart'; // 변경된 import 경로

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 1;
  bool _showScheduleScreen = false; // 변수명 변경: _showFeedingInfoScreen -> _showScheduleScreen

  void _toggleScheduleScreenVisibility(bool show) { // 함수명 변경
    print('Toggling Schedule Screen Visibility to: $show'); // 로그 추가
    setState(() {
      _showScheduleScreen = show;
      print('_showScheduleScreen is now: $_showScheduleScreen'); // 상태 변경 후 로그 추가
    });
  }

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const NotificationScreen(),
      HomeContentPage(onShowFeedingInfo: () => _toggleScheduleScreenVisibility(true)), // 함수 호출 변경
      const ProfileScreen(),
    ];
  }

  Widget _buildBody() {
    if (_selectedIndex == 1 && _showScheduleScreen) { // 조건 변경
      return ScheduleScreen(onBackPressed: () => _toggleScheduleScreenVisibility(false)); // 클래스명 및 함수 호출 변경
    }
    return IndexedStack(
      index: _selectedIndex,
      children: _pages,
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
                  if (index == 1) { // 홈 탭(인덱스 1)을 탭한 경우
                    if (_showScheduleScreen) { // 조건 변경
                      // ScheduleScreen이 현재 보이고 있다면, 이를 숨겨서 HomeContentPage로 돌아갑니다.
                      _showScheduleScreen = false; // 변수명 변경
                    }
                  } else { // 홈 탭 이외의 다른 탭을 탭한 경우
                    // 다른 탭으로 이동하면 항상 ScheduleScreen을 숨깁니다.
                    _showScheduleScreen = false; // 변수명 변경
                  }
                  // 실제로 선택된 탭의 인덱스를 업데이트합니다.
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
  final VoidCallback onShowFeedingInfo; // 이 콜백 이름은 그대로 두거나, onShowSchedule로 변경해도 됩니다.
                                      // 여기서는 의미 전달을 위해 HomeContentPage가 보여줘야 할 대상이 무엇인지 명확히 하는 현재 이름을 유지합니다.

  const HomeContentPage({super.key, required this.onShowFeedingInfo});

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
                    height: 1.4,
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
                        height: 1.3,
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
                        child: const _InfoCard(title: '다음 급식 시간', value: '19:00'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: onShowFeedingInfo,
                        child: const _InfoCard(title: '하루 급식량', value: '50g'),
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
