import 'package:flutter/material.dart';
import 'package:clario/widgets/empty_state.dart';

class TeacherOfferScreen extends StatelessWidget {
  const TeacherOfferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Moja ponuda")),
      body: const EmptyStateWidget(
        icon: Icons.co_present_outlined,
        title: "Tvoja ponuda",
        subtitle: "Predmeti, cene i termini koje nudiš učenicima.",
      ),
    );
  }
}