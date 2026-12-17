import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/theme_data.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/providers/viewed_recently_provider.dart';
import 'package:clario/screens/auth/login.dart';
import 'package:clario/screens/auth/register.dart';
import 'package:clario/screens/bookings_screen.dart';
import 'package:clario/screens/inner_screen/booking_details.dart';
import 'package:clario/screens/inner_screen/materials_screen.dart';
import 'package:clario/screens/inner_screen/teacher_details.dart';
import 'package:clario/screens/inner_screen/viewed_recently.dart';
import 'package:clario/screens/root_screen.dart';
import 'package:clario/screens/search_screen.dart';
import 'package:clario/screens/teacher/teacher_lessons_screen.dart';
import 'package:clario/screens/auth/forgot_password.dart';
import 'package:clario/screens/inner_screen/personal_data_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TeachersProvider()),
        ChangeNotifierProvider(create: (_) => BookingsProvider()),
        ChangeNotifierProvider(create: (_) => ViewedRecentlyProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Clario',
        theme: Styles.themeData(context: context),
        home: const RootScreen(),
        routes: {
          RootScreen.routeName: (context) => const RootScreen(),
          LoginScreen.routeName: (context) => const LoginScreen(),
          RegisterScreen.routeName: (context) => const RegisterScreen(),
          SearchScreen.routeName: (context) => const SearchScreen(),
          TeacherDetailsScreen.routeName: (context) =>
              const TeacherDetailsScreen(),
          ViewedRecentlyScreen.routeName: (context) =>
              const ViewedRecentlyScreen(),
          BookingsScreen.routeName: (context) => const BookingsScreen(),
          BookingDetailsScreen.routeName: (context) =>
              const BookingDetailsScreen(),
          MaterialsScreen.routeName: (context) => const MaterialsScreen(),
          TeacherLessonsScreen.routeName: (context) =>
              const TeacherLessonsScreen(),
          ForgotPasswordScreen.routeName: (context) =>
              const ForgotPasswordScreen(),
          PersonalDataScreen.routeName: (context) =>
              const PersonalDataScreen(),
        },
      ),
    );
  }
}