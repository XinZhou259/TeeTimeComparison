import 'package:flutter/material.dart';
import 'package:teetime_price_compare/data/sp_helper.dart';
import 'dart:developer';

class CourseSettingsPageSP extends StatefulWidget {
  const CourseSettingsPageSP({super.key});

  @override
  _CourseSettingsPageSPState createState() => _CourseSettingsPageSPState();
}

class _CourseSettingsPageSPState extends State<CourseSettingsPageSP> {
  SPHelper spHelper = SPHelper();
  Map<String, String> courseList = {}; // Initialize with empty map

  @override
  void initState() {
    super.initState();
    spHelper.init().then((_) {
      _fetchCourseList();
    });
  }

  Future<void> _fetchCourseList() async {
    courseList = await spHelper.getCourseList();
    log('Loaded course list: $courseList');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Add your courses preference here'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              //crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your courses',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Table(
                  border: TableBorder.all(),
                  columnWidths: const {
                    0: FlexColumnWidth(3),
                    1: FlexColumnWidth(6),
                    2: FlexColumnWidth(1.5),
                  },
                  children: [
                    const TableRow(
                      //decoration: BoxDecoration(color: Color.fromARGB(255, 183, 235, 124)),
                      children: [
                        TableCell(
                            child: Padding(
                          padding: EdgeInsets.all(6.0),
                          child: Text('Course Name',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.left),
                        )),
                        TableCell(
                            child: Padding(
                          padding: EdgeInsets.all(6.0),
                          child: Text('Course URL',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.left),
                        )),
                        TableCell(
                          child: Padding(
                            padding: EdgeInsets.all(6.0),
                            child: Text('Actions',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.left),
                          ),
                        ),
                      ],
                    ),
                    ...courseList.entries.map((entry) => TableRow(
                          children: [
                            TableCell(
                                child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Text(entry.key),
                            )),
                            TableCell(
                                child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Text(entry.value),
                            )),
                            TableCell(
                              child: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  deleteCourse(entry.key);
                                },
                              ),
                            ),
                          ],
                        )),
                  ],
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            showAddCourseDialog(context);
          },
          tooltip: 'Add Course',
          child: const Icon(Icons.add),
        ));
  }

  void showAddCourseDialog(BuildContext context) {
    String courseName = '';
    String courseUrl = '';

    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Add a new course'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(hintText: 'Course Name'),
                  onChanged: (value) {
                    courseName = value;
                  },
                ),
                TextField(
                  decoration: const InputDecoration(hintText: 'Course URL'),
                  onChanged: (value) {
                    courseUrl = value;
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () {
                    spHelper.addCourse(courseName, courseUrl);
                    Navigator.pop(context);
                    setState(() {
                      courseList[courseName] = courseUrl;
                    });
                  },
                  child: const Text('Add'))
            ],
          );
        });
  }

  Future<void> deleteCourse(String courseName) async {
    await spHelper.removeCourse(courseName); // Remove from SharedPreferences
    setState(() {
      courseList.remove(courseName); // Update local list
    });
  }
}
