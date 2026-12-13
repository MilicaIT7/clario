import 'package:flutter/material.dart';
import 'package:clario/widgets/label_text.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LabelTextWidget(label: "Clario"),
            SizedBox(height: 6),
            TitleTextWidget(label: "Pronađi profesora", fontSize: 26),
            SizedBox(height: 6),
            SubtitleTextWidget(label: "Privatni časovi na jednom mestu"),
          ],
        ),
      ),
    );
  }
}