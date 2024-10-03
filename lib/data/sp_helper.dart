import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';

class SPHelper {
  static late SharedPreferences _sharedPrefs;

  Future<void> init() async {
    _sharedPrefs = await SharedPreferences.getInstance();
  }

  Future<void> addCourse(String courseName, String courseUrl) async {
    await _sharedPrefs.setString(courseName, courseUrl);
    log('Course added: $courseName, $courseUrl');
  }

  Future<Map<String, String>> getCourseList() async {
    Map<String, String> courseList = {};
    Set<String> keys = _sharedPrefs.getKeys();
    for (String key in keys) {
      String? courseUrl = _sharedPrefs.getString(key);
      if (courseUrl != null) {
        courseList[key] = courseUrl;
        log(courseList[key]!);
      }
    }

    return courseList;
  }

  Future<void> removeCourse(String courseName) async {
    await _sharedPrefs.remove(courseName);
  }

  Future<List<String>?> getCourseNames() async {
    Set<String> keys = _sharedPrefs.getKeys();
    List<String> courseNames = [];
    for (String key in keys) {
      courseNames.add(key);
    }
    return courseNames;
  }
}
