// lib/schedule_model.dart

class Schedule {
  // id가 null일 수 있도록 'int?'로 변경합니다.
  final int? id;
  String time;
  int amount;

  // 생성자도 id가 필수가 아니도록 수정합니다.
  Schedule({this.id, required this.time, required this.amount});

  // toMap() 함수도 id가 null일 경우를 대비해 수정합니다.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'time': time,
      'amount': amount,
    };
  }

  // fromMap은 그대로 둡니다.
  factory Schedule.fromMap(Map<String, dynamic> map) {
    return Schedule(
      id: map['id'],
      time: map['time'],
      amount: map['amount'],
    );
  }
}