// lib/widgets/add_schedule_panel.dart

import 'package:flutter/material.dart';

// 스케줄 추가 패널 위젯
class AddSchedulePanel extends StatefulWidget {
  // '저장하기' 버튼을 눌렀을 때 호출될 콜백 함수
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

  // 시간을 선택하는 다이얼로그를 보여주는 함수
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      helpText: '시간 설정',
      builder: (context, child) {
        return Theme(
          // 앱의 전체적인 톤과 맞추기
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              dayPeriodShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // '저장하기' 버튼을 눌렀을 때 실행되는 함수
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
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min, // 내용물 크기만큼만 높이 차지
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 제목
            const Text(
              '스케줄 추가',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                fontFamily: 'Pretendard',
                color: Color(0xFF313131),
              ),
            ),
            const SizedBox(height: 32),
            // 시간 선택
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('시간 설정', style: TextStyle(fontFamily: 'Pretendard', fontSize: 16)),
              trailing: Text(
                _selectedTime.format(context),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, fontFamily: 'Pretendard', color: Color(0xFF313131)),
              ),
              onTap: () => _selectTime(context),
            ),
            const SizedBox(height: 16),
            // 급식량 입력
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '급식량 (g)',
                labelStyle: const TextStyle(fontFamily: 'Pretendard', color: Color(0xFF9D9D9D)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF313131), width: 1.5),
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
            // 저장하기 버튼
            ElevatedButton(
              onPressed: _saveSchedule,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF313131),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 0,
              ),
              child: const Text(
                '저장하기',
                style: TextStyle(fontSize: 16, fontFamily: 'Pretendard', fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
