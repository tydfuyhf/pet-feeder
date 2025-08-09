// lib/widgets/add_schedule_panel.dart

import 'package:flutter/material.dart';
import 'scrolling_time_picker.dart';
import '../functions/schedule_model.dart'; // Schedule 모델 import

// 스케줄 추가/수정 패널 위젯
class AddSchedulePanel extends StatefulWidget {
  // 콜백 함수: 저장 버튼을 눌렀을 때 호출
  final Function(String time, int amount) onSave;
  // 수정 모드일 때 전달받는 기존 스케줄 데이터 (null이면 추가 모드)
  final Schedule? existingSchedule;

  const AddSchedulePanel({
    super.key,
    required this.onSave,
    this.existingSchedule,
  });

  @override
  State<AddSchedulePanel> createState() => _AddSchedulePanelState();
}

class _AddSchedulePanelState extends State<AddSchedulePanel> {
  late TimeOfDay _selectedTime;
  late final TextEditingController _amountController;
  final _formKey = GlobalKey<FormState>();

  // 수정 모드인지 확인하는 getter
  bool get isEditing => widget.existingSchedule != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      // 수정 모드: 기존 데이터로 초기값 설정
      final parts = widget.existingSchedule!.time.split(':');
      _selectedTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      _amountController = TextEditingController(text: widget.existingSchedule!.amount.toString());
    } else {
      // 추가 모드: 현재 시간과 빈 값으로 초기화
      _selectedTime = TimeOfDay.now();
      _amountController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final String formattedTime = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
      final int amount = int.parse(_amountController.text);
      // 부모 위젯으로 데이터 전달
      widget.onSave(formattedTime, amount);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소', style: TextStyle(fontFamily: 'Pretendard', color: Color(0xFF9D9D9D), fontSize: 18, fontWeight: FontWeight.w400)),
                ),
                Text(
                  isEditing ? '스케줄 수정' : '스케줄 추가', // 모드에 따라 제목 변경
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, fontFamily: 'Pretendard', color: Color(0xFF313131)),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: _handleSave,
                  child: Text(
                    isEditing ? '저장' : '확인', // 모드에 따라 버튼 텍스트 변경
                    style: const TextStyle(fontFamily: 'Pretendard', color: Color(0xFF313131), fontSize: 18, fontWeight: FontWeight.w400),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ScrollingTimePicker(
              initialTime: _selectedTime,
              onTimeChanged: (newTime) {
                setState(() {
                  _selectedTime = newTime;
                });
              },
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '급식량 (g)',
                labelStyle: const TextStyle(fontFamily: 'Pretendard', color: Color(0xFF9D9D9D)),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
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
