import 'package:flutter/material.dart';
import 'package:clario/widgets/title_text.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil")),
      body: const Center(
        child: TitleTextWidget(label: "Moj profil"),
      ),
    );
  }
}