import 'package:teetime_price_compare/Shared/course_manage.dart';
import 'package:flutter/material.dart';
import 'package:teetime_price_compare/Shared/my_app_bar.dart';
import 'package:teetime_price_compare/data/http_helper.dart';
import 'package:teetime_price_compare/models/course.dart';

class CourseSettingsPage extends StatefulWidget {
  const CourseSettingsPage({super.key});

  @override
  _CourseSettingsPageState createState() => _CourseSettingsPageState();
}

class _CourseSettingsPageState extends State<CourseSettingsPage> {
  HttpHelper httpHelper = HttpHelper();
  CourseManage courseManage = CourseManage();
  List<Course> courseList = []; // Initialize with empty map

  @override
  void initState() {
    super.initState();
    loadCourses();
  }

  Future<void> loadCourses() async {
    courseList = await httpHelper.getCourses();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        //appBar: const MyAppBar(),
        appBar: AppBar(
          title: const Center(
              child: Text('Courses Settings',
                  style: TextStyle(
                      fontSize: 30, color: Color.fromARGB(255, 55, 62, 12)))),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              // When going back, pass true to indicate that the list should refresh
              Navigator.pop(context, true);
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              //crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add your courses preference here',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 55, 62, 12)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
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
                    ...courseList.map((course) => TableRow(
                          children: [
                            TableCell(
                                child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Text(course.courseName!),
                            )),
                            TableCell(
                                child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Text(course.courseURL!),
                            )),
                            TableCell(
                              child: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () async {
                                  courseList = await courseManage
                                      .deleteCourse(course.id!);
                                  setState(() {});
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
    final _formkey = GlobalKey<FormState>();
    String courseName = '';
    String courseUrl = '';

    String? validateCourseName(String? value) {
      if (value == null || value.isEmpty) {
        return 'Please enter course name';
      }
      if (value.length > 50) {
        return 'Course name can not be more than 50 characters';
      }
      return null;
    }

    String? validateCourseUrl(String? value) {
      if (value == null || value.isEmpty) {
        return 'Please enter course URL';
      }
      if (value.length > 200) {
        return 'Course URL can not be more than 200 characters';
      }
      return null;
    }

    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Add a new course'),
            content: Form(
                key: _formkey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      decoration:
                          const InputDecoration(hintText: 'Course Name'),
                      onChanged: (value) {
                        courseName = value;
                      },
                      validator: (value) => validateCourseName(value),
                    ),
                    TextFormField(
                      decoration: const InputDecoration(hintText: 'Course URL'),
                      onChanged: (value) {
                        courseUrl = value;
                      },
                      validator: (value) => validateCourseUrl(value),
                    ),
                  ],
                )),
            actions: [
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () async {
                    if (!_formkey.currentState!.validate()) {
                      return;
                    }
                    courseList =
                        await courseManage.addCourse(courseName, courseUrl);
                    setState(() {});
                    Navigator.pop(context);
                  },
                  child: const Text('Add')),
            ],
          );
        });
  }
}
