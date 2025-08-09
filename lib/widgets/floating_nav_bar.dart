// lib/widgets/floating_nav_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onItemTapped;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem('assets/icons/notification.svg', '알림', 0),
          _buildNavItem('assets/icons/home.svg', '홈', 1),
          _buildNavItem('assets/icons/profile.svg', '프로필', 2),
        ],
      ),
    );
  }

  Widget _buildNavItem(String svgPath, String label, int index) {
    final isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () => onItemTapped(index),
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              svgPath,
              width: 28,
              height: 28,
              colorFilter: ColorFilter.mode(
                isSelected ? const Color(0xFF313131) : const Color(0xFF9D9D9D),
                BlendMode.srcIn,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 13,
                color: isSelected ? const Color(0xFF313131) : const Color(0xFF9D9D9D),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
