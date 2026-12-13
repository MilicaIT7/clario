import 'package:flutter/material.dart';
import 'package:clario/consts/theme_data.dart';
import 'package:clario/screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Clario',
      theme: Styles.themeData(context: context),
            home: const HomeScreen(),
    );
  }
}