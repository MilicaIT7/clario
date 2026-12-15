import 'package:flutter/material.dart';
import 'package:clario/screens/search_screen.dart';
import 'package:clario/widgets/empty_state.dart';

class ViewedRecentlyScreen extends StatelessWidget {
  static const routeName = "/ViewedRecentlyScreen";
  const ViewedRecentlyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nedavno pregledani")),
      body: EmptyStateWidget(
        icon: Icons.history_rounded,
        title: "Još nema pregledanih profila",
        subtitle: "Ovde će se pojaviti profesori koje nedavno pogledaš.",
        buttonText: "Pronađi profesora",
        onPressed: () {
          Navigator.pushNamed(context, SearchScreen.routeName);
        },
      ),
    );
  }
}