import 'package:flutter/material.dart';
import 'package:clario/widgets/title_text.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Moji časovi")),
      body: const Center(
        child: TitleTextWidget(label: "Zakazani časovi"),
      ),
    );
  }
}