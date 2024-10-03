import 'dart:developer';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/course.dart';

class SQLHelper {
  static final SQLHelper _instance = SQLHelper._internal();
  static Database? _database;

  final String tableCourseInfo = 'course_info';
  final String tableTeeTimeCollection = 'tee_time_collection';

  final int version = 1;

  SQLHelper._internal();

  factory SQLHelper() {
    return _instance;
  }

  // CourseInfo table columns
  final String colCourseId = 'id';
  final String colCourseName = 'courseName';
  final String colCourseUrl = 'courseUrl';

  // TeeTimeCollection table columns
  final String colTeeTimeId = 'id';
  final String colCourseIdFk = 'course_id'; // Foreign key to course_info
  final String colDate = 'Date'; // Date of the tee time
  final String colTeeTime = 'tee_time';
  final String colNumPlayers = 'num_players';
  final String colPrice = 'price';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('golf_app.db');
    return _database!;
  }

  Future<Database> _initDB(String dbFileName) async {
    log("before get database path");
    final dbPath = await getDatabasePath(dbFileName);
    log("after get database path");

    return await databaseFactoryFfi.openDatabase(dbPath,
        options: OpenDatabaseOptions(
          version: version,
          onCreate: _createDB,
          onUpgrade: _upgradeDB,
          onOpen: (db) {
            log('Database opened successfully');
          },
        ));
  }

  Future<String> getDatabasePath(String dbFileName) async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, dbFileName);
    log('Database path: $path');
    return path;
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''CREATE TABLE $tableCourseInfo (
      $colCourseId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colCourseName TEXT NOT NULL,
      $colCourseUrl TEXT NOT NULL
    )''');

    await db.execute('''CREATE TABLE $tableTeeTimeCollection (
      $colTeeTimeId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colCourseIdFk INTEGER NOT NULL,
      $colDate TEXT NOT NULL,
      $colTeeTime TEXT NOT NULL,
      $colNumPlayers INTEGER NOT NULL,
      $colPrice TEXT NOT NULL,    
      FOREIGN KEY ($colCourseIdFk) REFERENCES $tableCourseInfo ($colCourseId)
    )''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Implement logic for upgrading database schema when version changes
  }

  Future<int> addCourse(Course courseInfo) async {
    final db = await database;
    return await db.insert(tableCourseInfo, courseInfo.toJson());
  }

  Future<int> deleteCourse(String courseName) async {
    final db = await database;
    return await db.delete(
      tableCourseInfo,
      where: '$colCourseName = ?',
      whereArgs: [courseName],
    );
  }

  Future<List<Course>> getAllCourses() async {
    final db = await database;
    //return await db.query(tableCourseInfo);
    List<Map<String, dynamic>> courseList = await db.query(
      tableCourseInfo,
      columns: [colCourseName, colCourseUrl], // Specify the columns you need
    );
    List<Course> courseInfo = [];
    for (int i = 0; i < courseList.length; i++) {
      courseInfo.add(Course.fromJson(courseList[i]));
    }

    return courseInfo;
  }

  Future<int> addTeeTime(Map<String, dynamic> teeTimeData) async {
    final db = await database;
    return await db.insert(tableTeeTimeCollection, teeTimeData);
  }

  Future<List<Map<String, dynamic>>> getAllTeeTimes() async {
    final db = await database;
    return await db.query(tableTeeTimeCollection);
  }
}
