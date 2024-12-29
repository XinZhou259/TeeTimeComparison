import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:teetime_price_compare/models/course.dart';
import 'package:teetime_price_compare/models/teetime.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class HttpHelper {
  //final String domain = "localhost:7190";
  final String domain;

  HttpHelper() : domain = dotenv.env['API_URL']!;

  Future<List<Course>> getCourses() async {
    final String courseUrl = "https://$domain/courses";
    try {
      var response = await http.get(Uri.parse(courseUrl));
      if (response.statusCode == 200) {
        List<dynamic> parsedJson = json.decode(response.body);

        List<Course> courseList =
            parsedJson.map((course) => Course.fromJson(course)).toList();

        return courseList;
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<void> addCourse(String courseName, String courseUrl) async {
    final String addCourseUrl = "https://$domain/courses";
    try {
      var response = await http.post(Uri.parse(addCourseUrl),
          body: json.encode({"courseName": courseName, "courseUrl": courseUrl}),
          headers: {"Content-Type": "application/json"});
      if (response.statusCode == 200) {
        return;
      } else {
        return;
      }
    } catch (e) {
      return;
    }
  }

  Future<void> deleteCourse(int id) async {
    final String deleteCourseUrl = "https://$domain/courses/$id";
    try {
      var response = await http.delete(Uri.parse(deleteCourseUrl));
      if (response.statusCode == 200) {
        return;
      } else {
        return;
      }
    } catch (e) {
      return;
    }
  }

  Future<List<TeeTime>> getTeeTimes(int courseId, DateTime selectedDate,
      TimeOfDay startTime, TimeOfDay endTime) async {
    final String date = formatDate(selectedDate);
    final String sTime = formatTimeOfDay(startTime);
    final String eTime = formatTimeOfDay(endTime);
    final String teeTimeUrl =
        "https://$domain/courses/$courseId/teetimes?date=$date&starttime=$sTime&endtime=$eTime";

    try {
      var response = await http.get(Uri.parse(teeTimeUrl));
      log(response.body);
      log(response.statusCode.toString());

      if (response.statusCode == 200) {
        List<dynamic> parsedJson = json.decode(response.body);
        log(parsedJson.toString());

        List<TeeTime> teeTimeList =
            parsedJson.map((teeTime) => TeeTime.fromJson(teeTime)).toList();
        for (var teeTime in teeTimeList) {
          log(teeTime.id.toString());
          log(teeTime.time.toString());
        }

        return teeTimeList;
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  String formatTimeOfDay(TimeOfDay time) {
    final hours = time.hour.toString().padLeft(2, '0');
    final minutes = time.minute.toString().padLeft(2, '0');
    return '$hours:$minutes:00'; // Assuming the API expects a full time like "HH:mm:ss"
  }

  String formatDate(DateTime date) {
    return "${date.year.toString()}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
