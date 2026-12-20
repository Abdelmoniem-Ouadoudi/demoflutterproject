import 'package:flutter/material.dart';
import 'pages/calculs.page.dart';
import 'pages/home.page.dart';
import 'pages/home1.page.dart';
import 'pages/media.page.dart';
import 'pages/students.page.dart';
import 'pages/weather.page.dart';
import 'theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Static routes: pages opened by name, with no data.
      initialRoute: '/',
      routes: {
        '/': (context) => const MyHomePage(),
        '/home1': (context) => const Home1Page(),
        '/calculs': (context) => const CalculsPage(),
        '/media': (context) => const MediaPage(),
        '/weather': (context) => const Weather(),
        '/students': (context) => const StudentsPage(),
      },
    );
  }
}
