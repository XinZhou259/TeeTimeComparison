import 'package:flutter/material.dart';

class TeeTime {
  int? id;
  DateTime? date;
  TimeOfDay? time;
  int? numOfPlayer;
  double? price;

  TeeTime({this.id, this.date, this.time, this.numOfPlayer, this.price});

  TeeTime.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    date = DateTime.parse(json['date']);
    time = TimeOfDay(
      hour: int.parse(json['time'].split(':')[0]), // Convert to int
      minute: int.parse(json['time'].split(':')[1]),
    );
    numOfPlayer = json['numberOfPlayer'];
    price = (json['price'] as num).toDouble(); // Safely convert price to double
  }
}

class TeeTimeCollection {
  String? courseName;
  List<TeeTime>? teeTimes;

  TeeTimeCollection({this.courseName, this.teeTimes});
}
