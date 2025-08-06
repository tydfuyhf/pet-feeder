// lib/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'schedule_model.dart'; // Schedule 모델 import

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

  // DB가 처음 생성될 때 테이블을 만드는 함수
  Future<void> _onCreate(Database db, int version) async {
    // 1. 급식 기록 테이블
    await db.execute('''
      CREATE TABLE feeding_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        scheduleId INTEGER NOT NULL,
        time TEXT NOT NULL,
        weight REAL NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // 2. 스케줄 목록 테이블 (id가 자동으로 증가하도록 수정)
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


  // --- 스케줄(Schedule) 관련 함수들 ---
  // 스케줄 추가 또는 수정 (업데이트 또는 삽입 - 'upsert' 로직으로 변경됨)
  // [수정] 새 스케줄 '추가' 전용 함수
  Future<Schedule> insertSchedule(Schedule schedule) async {
    final db = await database;
    // DB에 insert하고, 자동 생성된 id를 반환받습니다.
    final id = await db.insert(
      'schedules',
      schedule.toMap(), // 이 때 schedule 객체의 id는 null이어야 합니다.
    );
    // 새로 생성된 id를 포함한 Schedule 객체를 반환합니다.
    return Schedule(id: id, time: schedule.time, amount: schedule.amount);
  }

  // 스케줄 '수정' 전용 함수
  Future<void> updateSchedule(Schedule schedule) async {
    final db = await database;
    await db.update(
      'schedules',
      schedule.toMap(),
      where: 'id = ?', // id가 일치하는 항목을 찾아서
      whereArgs: [schedule.id], // 수정합니다.
    );
  }

  // 모든 스케줄 조회
  Future<List<Schedule>> getSchedules() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('schedules', orderBy: 'time ASC');
    if (maps.isEmpty) {
      return [];
    }
    return List.generate(maps.length, (i) {
      return Schedule.fromMap(maps[i]);
    });
  }

  // 스케줄 삭제
  Future<void> deleteSchedule(int id) async {
    final db = await database;
    await db.delete(
      'schedules',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}