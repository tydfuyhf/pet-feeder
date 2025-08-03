import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6), // Overall screen background
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 21.0, vertical: 10.0),
        children: [
          const SizedBox(height: 52),
          // Today's Notifications
          const Text(
            '오늘', // 'Today' in Korean
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Pretendard',
              color: Color(0xFF9D9D9D),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 13),
          _buildNotificationCard(
            context,
            'assets/images/cat_image_1.png', // Replace with your image path
            '루이', // 'Louis' in Korean
            '급식을 5g 남겼어요.', // 'Left 5g of food.'
            '방금 전', // 'Just now'
          ),
          const SizedBox(height: 52),

          // Last 7 Days Notifications
          const Text(
            '최근 7일', // 'Last 7 days' in Korean
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Pretendard',
              color: Color(0xFF9D9D9D),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 13),
          _buildNotificationCard(
            context,
            'assets/images/cat_image_2.png', // Replace with your image path
            '레오', // 'Leo' in Korean
            '급식을 5g 남겼어요.', // 'Left 5g of food.'
            '3일 전', // '3 days ago'
          ),
          // You can add more notification cards here for the last 7 days
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    String imagePath,
    String name,
    String message,
    String time,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundImage: AssetImage(
              imagePath,
            ), // Use AssetImage for local images
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // This Row now contains the name and time, putting them on the same line
                Row(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontFamily: 'Pretendard',
                        color: Color(0xFF313131),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(), // Pushes the next widget to the end of the Row
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 13,
                        fontFamily: 'Pretendard',
                        color: Color(0xFF9D9D9D),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                Text(
                  message,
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
