import 'package:flutter/material.dart';
import 'package:clario/widgets/title_text.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pretraga")),
      body: const Center(
        child: TitleTextWidget(label: "Pretraga profesora"),
      ),
    );
  }
}