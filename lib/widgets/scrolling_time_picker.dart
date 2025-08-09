// lib/widgets/scrolling_time_picker.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ScrollingTimePicker extends StatelessWidget {
  final TimeOfDay initialTime;
  final Function(TimeOfDay) onTimeChanged;

  const ScrollingTimePicker({
    super.key,
    required this.initialTime,
    required this.onTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final initialDateTime = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      initialTime.hour,
      initialTime.minute,
    );

    // [수정] Container로 감싸고 너비를 최대로 설정하여 꽉 차게 만듭니다.
    return SizedBox(
      height: 150, // 피커의 높이를 지정합니다.
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.time,
        initialDateTime: initialDateTime,
        use24hFormat: true,
        minuteInterval: 1,
        onDateTimeChanged: (DateTime newDateTime) {
          onTimeChanged(TimeOfDay.fromDateTime(newDateTime));
        },
        itemExtent: 40,
      ),
    );
  }
}
