import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:teetime_price_compare/data/http_helper.dart';
import 'package:teetime_price_compare/models/course.dart';
import 'package:teetime_price_compare/models/teetime.dart';

class CourseManage {
  final HttpHelper httpHelper = HttpHelper();
  List<Course> courseList = [];

  Future<List<Course>> getCourse() async {
    try {
      courseList = await httpHelper.getCourses();
      return courseList;
    } catch (e) {
      log('Error fetching courses: $e');
      // Handle the error appropriately, maybe show a message to the user
      rethrow; // Add a throw statement to ensure a non-null value is returned
    }
  }

  List<String> getCourseNames(List<Course> courseList) {
    List<String> courseNames = [];
    for (var course in courseList) {
      courseNames.add(course.courseName!);
    }
    return courseNames;
  }

  Course getCourseByName(String courseName, List<Course> courseList) {
    Course course =
        courseList.firstWhere((course) => course.courseName == courseName);
    return course;
  }

  Future<List<Course>> addCourse(String courseName, String courseUrl) async {
    if (courseName.isEmpty || courseUrl.isEmpty) {
      return courseList;
    }
    try {
      await httpHelper.addCourse(courseName, courseUrl);
      courseList = await httpHelper
          .getCourses(); //cause id will generate after add course, so need to get the latest course list
      return courseList;
    } on Exception catch (e) {
      log('Error adding course: $e');
      rethrow;
      // TODO
    }
  }

  Future<List<Course>> deleteCourse(int id) async {
    try {
      await httpHelper.deleteCourse(id);
    } on Exception catch (e) {
      log('Error deleting course: $e');
      rethrow;
    }

    try {
      courseList = await httpHelper.getCourses();
    } on Exception catch (e) {
      log('Error deleting course: $e');
      rethrow;
    }
    return courseList;
  }

  Future<List<TeeTime>> getTeeTimes(int courseId, DateTime selectedDate,
      TimeOfDay startTime, TimeOfDay endTime) async {
    try {
      return await httpHelper.getTeeTimes(
          courseId, selectedDate, startTime, endTime);
    } on Exception catch (e) {
      log('Error deleting course: $e');
      rethrow;
    }
  }
}
