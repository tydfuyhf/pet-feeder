// lib/functions/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'schedule_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'feeder_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE feeding_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        scheduleId INTEGER NOT NULL,
        time TEXT NOT NULL,
        weight REAL NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        time TEXT NOT NULL,
        amount INTEGER NOT NULL
      )
    ''');
  }

  // --- 급식 기록(History) 관련 함수들 ---
  Future<void> insertHistory(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('feeding_history', {
      'scheduleId': data['id'],
      'time': data['time'],
      'weight': data['weight'],
      'createdAt': DateTime.now().toIso8601String(),
    },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getHistoryForNotifications() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT
        h.createdAt,
        s.amount AS scheduledAmount,
        h.weight AS dispensedAmount
      FROM feeding_history h
      INNER JOIN schedules s ON h.scheduleId = s.id
      ORDER BY h.createdAt DESC
    ''');
    return result;
  }


  // --- 스케줄(Schedule) 관련 함수들 ---

  // [추가] 서버 데이터와 로컬 DB를 동기화하는 함수
  Future<void> syncSchedules(List<Schedule> schedules) async {
    final db = await database;
    // Batch를 사용하면 여러 작업을 하나의 트랜잭션으로 처리하여 성능이 향상됩니다.
    await db.transaction((txn) async {
      // 1. 기존의 모든 스케줄을 삭제합니다.
      await txn.delete('schedules');
      // 2. 서버에서 받은 새 스케줄 목록을 삽입합니다.
      for (final schedule in schedules) {
        await txn.insert('schedules', schedule.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<Schedule> insertSchedule(Schedule schedule) async {
    final db = await database;
    final id = await db.insert(
      'schedules',
      schedule.toMap(),
    );
    return Schedule(id: id, time: schedule.time, amount: schedule.amount);
  }

  // [수정] updateSchedule 함수가 수정된 객체를 반환하도록 변경
  Future<Schedule> updateSchedule(Schedule schedule) async {
    final db = await database;
    await db.update(
      'schedules',
      schedule.toMap(),
      where: 'id = ?',
      whereArgs: [schedule.id],
    );
    return schedule;
  }

  Future<List<Schedule>> getSchedules() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('schedules', orderBy: 'time ASC');
    return List.generate(maps.length, (i) {
      return Schedule.fromMap(maps[i]);
    });
  }

  Future<void> deleteSchedule(int id) async {
    final db = await database;
    await db.delete(
      'schedules',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // lib/functions/database_helper.dart 파일에 추가할 코드

  // [추가] 모든 급식 기록을 삭제하는 함수
  Future<void> clearAllHistory() async {
    final db = await database;
    await db.delete('feeding_history');
    print('All feeding history has been cleared.');
  }
}
