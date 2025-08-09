import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
