// test/database_helper_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// 테스트하려는 파일들을 import 합니다.
import 'package:application_v0_1/functions/database_helper.dart';
import 'package:application_v0_1/functions/schedule_model.dart';

// main 함수가 테스트의 시작점입니다.
void main() {
  // 테스트를 위해 sqflite FFI를 초기화하는 설정입니다.
  // 모든 테스트가 시작되기 전에 딱 한 번만 실행됩니다.
  setUpAll(() {
    sqfliteFfiInit();
    // 데이터베이스 생성 방식을 테스트용(in-memory)으로 변경합니다.
    databaseFactory = databaseFactoryFfi;
  });

  // 'group'은 연관된 테스트들을 묶어주는 역할을 합니다.
  group('DatabaseHelper 스케줄 테스트', () {
    test('새로운 스케줄을 추가하고, 잘 추가되었는지 확인합니다.', () async {
      // 1. 준비 (Arrange)
      final dbHelper = DatabaseHelper();
      final newSchedule = Schedule(time: '09:00', amount: 50);

      // 2. 실행 (Act)
      await dbHelper.insertSchedule(newSchedule);
      final schedules = await dbHelper.getSchedules();

      // 3. 검증 (Assert)
      // getSchedules()로 가져온 목록이 비어있지 않은지 확인
      expect(schedules, isNotEmpty);
      // 목록의 첫 번째 항목의 시간이 '09:00'인지 확인
      expect(schedules.first.time, '09:00');
      // 목록의 첫 번째 항목의 양이 50인지 확인
      expect(schedules.first.amount, 50);
    });

    test('스케줄을 삭제하고, 잘 삭제되었는지 확인합니다.', () async {
      // 1. 준비
      final dbHelper = DatabaseHelper();
      // 위 테스트에서 추가한 스케줄이 남아있을 수 있으므로, ID를 특정하기 위해
      // 먼저 스케줄을 하나 추가합니다.
      final scheduleToDelete = await dbHelper.insertSchedule(Schedule(time: '12:00', amount: 30));
      final int idToDelete = scheduleToDelete.id!;

      // 2. 실행
      await dbHelper.deleteSchedule(idToDelete);
      final schedules = await dbHelper.getSchedules(); // 전체 목록 다시 조회

      // 3. 검증
      // 전체 목록을 확인하여, 삭제한 ID를 가진 스케줄이 없는지 확인합니다.
      expect(schedules.any((s) => s.id == idToDelete), isFalse);
    });

    // 여기에 update, syncSchedules 등 다른 함수에 대한 테스트도 추가할 수 있습니다.
  });
}