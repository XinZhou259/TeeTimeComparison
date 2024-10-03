import 'dart:io'; // Add this line to import the 'dart:io' package
import 'package:flutter/material.dart';
import 'package:teetime_price_compare/Screens/course_setting_page.dart';
import 'package:teetime_price_compare/Screens/home_page.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Find your tee time',
      theme: ThemeData(
        colorScheme:
            ColorScheme.fromSeed(seedColor: Color.fromARGB(255, 185, 79, 243)),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Color.fromARGB(255, 185, 79, 243),
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white,
        ),
        useMaterial3: true,
      ),
      /* routes: {
        "/": (context) => const HomePage(),
        "/course_setting": (context) => CourseSettingsPage(),
      },
      initialRoute: "/", */
      home: const HomePage(),
    );
  }
}
