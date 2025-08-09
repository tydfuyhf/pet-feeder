// lib/widgets/add_schedule_panel.dart

import 'package:flutter/material.dart';
import 'scrolling_time_picker.dart'; // 스크롤 피커 위젯 import

// 스케줄 추가 패널 위젯
class AddSchedulePanel extends StatefulWidget {
  // '추가하기' 버튼을 눌렀을 때 호출될 콜백 함수
  final Function(String time, int amount) onScheduleAdded;

  const AddSchedulePanel({super.key, required this.onScheduleAdded});

  @override
  State<AddSchedulePanel> createState() => _AddSchedulePanelState();
}

class _AddSchedulePanelState extends State<AddSchedulePanel> {
  // 사용자가 선택한 시간을 저장
  TimeOfDay _selectedTime = TimeOfDay.now();
  // 급식량 입력을 위한 컨트롤러
  final TextEditingController _amountController = TextEditingController();
  // 입력 폼의 유효성 검사를 위한 키
  final _formKey = GlobalKey<FormState>();

  // '추가하기' 버튼을 눌렀을 때 실행되는 함수
  void _saveSchedule() {
    // 입력값이 유효한지 확인
    if (_formKey.currentState!.validate()) {
      // "HH:mm" 형식으로 시간 포맷팅
      final String formattedTime = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
      final int amount = int.parse(_amountController.text);
      // 콜백 함수를 호출하여 ScheduleScreen에 데이터 전달
      widget.onScheduleAdded(formattedTime, amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 키보드가 올라왔을 때 UI가 가려지지 않도록 패딩 추가
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 26,
        right: 26,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min, // 내용물 크기만큼만 높이 차지
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 헤더 UI
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  // [수정] 버튼의 기본 패딩과 최소 크기를 제거합니다.
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    '취소',
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      color: Color(0xFF9D9D9D),
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const Text(
                  '스케줄 추가',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Pretendard',
                    color: Color(0xFF313131),
                  ),
                ),
                TextButton(
                  // [수정] 버튼의 기본 패딩과 최소 크기를 제거합니다.
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: _saveSchedule,
                  child: const Text(
                    '확인',
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      color: Color(0xFF313131),
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 시간 선택 UI
            ScrollingTimePicker(
              initialTime: _selectedTime,
              onTimeChanged: (newTime) {
                setState(() {
                  _selectedTime = newTime;
                });
              },
            ),

            const SizedBox(height: 24),
            // 급식량 입력창 스타일
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '급식량 (g)',
                labelStyle: const TextStyle(fontFamily: 'Pretendard', color: Color(0xFF9D9D9D)),
                filled: true,
                fillColor: const Color(0xFFF0F0F0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '급식량을 입력해주세요.';
                }
                if (int.tryParse(value) == null) {
                  return '숫자만 입력해주세요.';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
