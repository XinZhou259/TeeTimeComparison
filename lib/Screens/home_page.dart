import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:teetime_price_compare/Screens/course_setting_page.dart';
import 'package:teetime_price_compare/Screens/result_page.dart';
import 'package:teetime_price_compare/Shared/my_app_bar.dart';
import 'package:teetime_price_compare/Shared/course_manage.dart';
import 'package:teetime_price_compare/models/course.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  CourseManage courseManage = CourseManage();
  List<Course> courseList = [];
  List<String> courseNames = [];

  int courseCount = 2;
  List<int> courseCountDropdown = [2];

  List<String?> selectedCourse = [null, null];

  DateTime? selectedDate;

  Map<String, TimeOfDay?> timePeriod = {
    'fromTime': null,
    'toTime': null,
  };

  TextEditingController date = TextEditingController();
  TextEditingController fromTimeController = TextEditingController();
  TextEditingController toTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadCourseNames();
  }

  Future<void> loadCourseNames() async {
    courseList = await courseManage.getCourse();
    courseNames = courseManage.getCourseNames(courseList);
    updateCourseCountDropdown();
    setState(() {
      log(courseNames.toString());
      log(courseCountDropdown.toString());
    });
  }

  void updateCourseCountDropdown() {
    int numOfCourses = courseNames.length;
    courseCountDropdown = List.generate(
      numOfCourses -
          1, // number of items will be generated, if there are 5 courses, it will generate four options : 2,3,4,5
      (index) =>
          index + 2, // Start from 2 up to the number of available courses
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: const MyAppBar(),
        body: ListView(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                      'Make your tee time selection easier by comparing prices from multiple cources.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                        fontSize: 25,
                      ))),
            ),
            Container(
              child: courseCountSelectionRow(),
            ),
            //Course selection rows
            buildCourseList(),

            Row(children: [
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, right: 50),
                  child: TextField(
                    controller: date,
                    decoration: InputDecoration(
                      hintText: 'Select the date',
                      suffixIcon: IconButton(
                        onPressed: () {
                          selectDate(context);
                        },
                        icon: const Icon(Icons.calendar_today),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, right: 50),
                  child: TextField(
                    controller: fromTimeController,
                    decoration: InputDecoration(
                      hintText: "From time",
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.alarm),
                        onPressed: () {
                          selectTime(context, 'fromTime', fromTimeController);
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, right: 50),
                  child: TextField(
                    controller: toTimeController,
                    decoration: InputDecoration(
                      hintText: "To time",
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.alarm),
                        onPressed: () {
                          selectTime(context, 'toTime', toTimeController);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Container(
                alignment: Alignment.center,
                child: SizedBox(
                    width: 200,
                    height: 40,
                    child: ElevatedButton(
                        onPressed: () {
                          navigateToResults();
                        },
                        child: const Text('Compare Prices'))),
              ),
            ),
          ],
        ),
        //bottomNavigationBar: BottomMenu(),
        floatingActionButton: ElevatedButton(
          onPressed: () {
            navigateToCourseSetting(context);
          },
          child: const Icon(Icons.settings),
        ));
  }

  Future<void> navigateToCourseSetting(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CourseSettingsPage()),
    );

    // After coming back, refresh the course list
    if (result == true) {
      await loadCourseNames();
      //add following two lines to avoid error occur when delete a course in setting page, then go back to home page
      selectedCourse.fillRange(0, selectedCourse.length, null);
      courseCount = 2; // This function will reload course list

      date.clear();
      fromTimeController.clear();
      toTimeController.clear();
    }
  }

  void navigateToResults() {
    if (!selectedCourse.contains(null) &&
        selectedDate != null &&
        timePeriod['fromTime'] != null &&
        timePeriod['toTime'] != null) {
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultPage(
              selectedDate: selectedDate!,
              startTime: timePeriod['fromTime']!,
              endTime: timePeriod['toTime']!,
              courseList: getCourseListForResultPage(selectedCourse),
            ),
          ));
    }
    if (selectedCourse.contains(null)) {
      showAlertDialog("Course", context);
    } else if (selectedDate == null) {
      showAlertDialog("Date", context);
    } else if (timePeriod['fromTime'] == null) {
      showAlertDialog("From Time", context);
    } else if (timePeriod['toTime'] == null) {
      showAlertDialog("To Time", context);
    }
  }

  List<Course> getCourseListForResultPage(List<String?> selectedCourses) {
    List<Course> courseListForResultPage = [];
    for (var courseName in selectedCourses) {
      Course course = courseManage.getCourseByName(courseName!, courseList);
      courseListForResultPage.add(course);
    }
    return courseListForResultPage;
  }

  Future<dynamic> showAlertDialog(
      String fieldName, BuildContext context) async {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
              title: const Text("Info"),
              content: Text(
                "Please select ${fieldName}.",
                style: const TextStyle(
                  fontSize: 20,
                ),
                textAlign: TextAlign.center,
              ),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text("OK"))
              ]);
        });
  }

  Future selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      selectedDate = picked;

      setState(() {
        date.text = picked.year.toString() +
            "-" +
            picked.month.toString() +
            "-" +
            picked.day.toString();
      });
    }
  }

  Future<void> selectTime(BuildContext context, String timeKey,
      TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      timePeriod[timeKey] = picked;

      setState(() {
        controller.text =
            picked.hour.toString() + ":" + picked.minute.toString() + " ";
      });
    }
  }

  Row courseCountSelectionRow() {
    return Row(
      children: [
        const Expanded(
          flex: 6,
          child: Padding(
            padding: EdgeInsets.only(left: 10, top: 50, bottom: 30, right: 50),
            child: Text("How many courses do you want to compare?",
                style: TextStyle(
                    fontSize: 20, color: Color.fromARGB(255, 71, 79, 15))),
          ),
        ),
        Expanded(
          flex: 1,
          child: setCourseCount(),
        ),
        Expanded(flex: 4, child: Text(" ")),
      ],
    );
  }

  Widget buildCourseList() {
    return Wrap(
      spacing: 10.0, // Space between items
      runSpacing: 10.0, // Space between lines
      children: List.generate(courseCount, (i) {
        return courseNameRow(i);
      }),
    );
  }

  Widget courseNameRow(int index) {
    return Container(
      padding: EdgeInsets.all(5),
      height: 40,
      width: 300,
      margin: EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCourse[index],
          hint: const Text('Select a course'),
          items: courseNames.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (String? newValue) {
            selectedCourse[index] = newValue!;
            setState(() {});
          },
        ),
      ),
    );
  }

  DropdownButton<int> setCourseCount() {
    //set the number of courses to compare, default is 2, max is 6, user can change it from dropdown
    return DropdownButton<int>(
      value: courseCount,
      items: courseCountDropdown.map((int value) {
        return DropdownMenuItem<int>(
          value: value,
          child: Text(value.toString()),
        );
      }).toList(),
      onChanged: (int? newValue) {
        setState(() {
          courseCount = newValue!;
          log(courseCount.toString());
          if (selectedCourse.length < courseCount) {
            selectedCourse.addAll(List<String?>.filled(
                courseCount - selectedCourse.length, null));
          } else if (selectedCourse.length > courseCount) {
            selectedCourse.removeRange(courseCount, selectedCourse.length);
          }
          log(selectedCourse.length.toString());
        });
      },
    );
  }
}
