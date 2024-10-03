import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:teetime_price_compare/Shared/my_app_bar.dart';
import 'package:teetime_price_compare/models/course.dart';
import 'package:teetime_price_compare/shared/course_manage.dart';
import 'package:teetime_price_compare/models/teetime.dart';

class ResultPage extends StatefulWidget {
  final DateTime selectedDate;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final List<Course> courseList;

  const ResultPage({
    super.key,
    required this.selectedDate,
    required this.startTime,
    required this.endTime,
    required this.courseList,
  });

  @override
  State<ResultPage> createState() => _ResultPageTestState();
}

class _ResultPageTestState extends State<ResultPage> {
  CourseManage courseManage = CourseManage();
  List<TeeTimeCollection> teeTimeCollection = [];

  @override
  void initState() {
    super.initState();
    loadTeeTime();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MyAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: teeTimeCollection
              .expand(
                  (collection) => buildTeeTimeRowsWithCourseName(collection))
              .toList(),
        ),
      ),
    );
  }

  Future<void> loadTeeTime() async {
    for (var course in widget.courseList) {
      List<TeeTime> teeTimeList = await courseManage.getTeeTimes(
        course.id!,
        widget.selectedDate,
        widget.startTime,
        widget.endTime,
      );
      teeTimeCollection.add(
        TeeTimeCollection(
          courseName: course.courseName,
          teeTimes: teeTimeList,
        ),
      );
    }

    setState(() {});
  }

  List<Row> buildTeeTimeRowsWithCourseName(
      TeeTimeCollection teeTimeCollection) {
    List<Row> teeTimesRowsWithCourseName = [];

    teeTimesRowsWithCourseName
        .add(buildCourseNameRow(teeTimeCollection.courseName!));
    List<Card> teeTimeCards = buildTeeTimeCards(teeTimeCollection.teeTimes!);
    for (int i = 0; i < teeTimeCards.length; i++) {
      Row teeTimeCardRow = Row(
        children: [
          Expanded(child: teeTimeCards[i]),
          Expanded(
              child:
                  ++i < teeTimeCards.length ? teeTimeCards[i] : const Card()),
          Expanded(
              child: ++i < teeTimeCards.length ? teeTimeCards[i] : const Card())
        ],
      );

      teeTimesRowsWithCourseName.add(teeTimeCardRow);
    }
    return teeTimesRowsWithCourseName;
  }

  Row buildCourseNameRow(String courseName) {
    return Row(
      children: [
        Expanded(
          child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Tee Times of $courseName on ${DateFormat('yyyy-MM-dd').format(widget.selectedDate)}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              )),
        ),
      ],
    );
  }

  List<Card> buildTeeTimeCards(List<TeeTime> teeTimes) {
    if (teeTimes.isEmpty) {
      return [
        const Card(
            child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('No Tee Times available')))
      ];
    }
    return teeTimes
        .map(
          (teeTime) => Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      'Tee Time: ${DateFormat('HH:mm').format(DateTime(1, 1, 1, teeTime.time!.hour, teeTime.time!.minute))}'),
                  Text('Price: \$${teeTime.price}'),
                  Text('Players: ${teeTime.numOfPlayer}'),
                ],
              ),
            ),
          ),
        )
        .toList();
  }
}
