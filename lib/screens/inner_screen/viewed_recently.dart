import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/models/teacher_model.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/providers/viewed_recently_provider.dart';
import 'package:clario/screens/inner_screen/teacher_details.dart';
import 'package:clario/screens/search_screen.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/bookings/slot_picker_sheet.dart';
import 'package:clario/widgets/empty_state.dart';
import 'package:clario/widgets/teachers/teacher_card.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/user_provider.dart';

class ViewedRecentlyScreen extends StatelessWidget {
  static const routeName = "/ViewedRecentlyScreen";
  const ViewedRecentlyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewedProvider = Provider.of<ViewedRecentlyProvider>(context);
    final userId = Provider.of<UserProvider>(context).getUser?.id;
    final bookingsProvider = Provider.of<BookingsProvider>(context);
    final teachersProvider =
        Provider.of<TeachersProvider>(context, listen: false);

    // Od sačuvanih id-jeva pravimo listu profesora
    final teachers = viewedProvider.getViewedItems
        .map((v) => teachersProvider.findById(v.teacherId))
        .whereType<TeacherModel>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nedavno pregledani"),
        actions: [
          if (teachers.isNotEmpty)
            IconButton(
              tooltip: "Obriši istoriju",
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () {
                MyAppFunctions.showErrorOrWarningDialog(
                  context: context,
                  isError: false,
                  subtitle: "Obrisati istoriju pregledanih profila?",
                  confirmText: "Obriši",
                  fct: () => viewedProvider.clearViewed(),
                );
              },
            ),
        ],
      ),
      body: teachers.isEmpty
          ? EmptyStateWidget(
              icon: Icons.history_rounded,
              title: "Još nema pregledanih profila",
              subtitle: "Ovde će se pojaviti profesori koje nedavno pogledaš.",
              buttonText: "Pronađi profesora",
              onPressed: () {
                Navigator.pushNamed(context, SearchScreen.routeName);
              },
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: teachers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final t = teachers[index];
                return TeacherCard(
                  name: t.name,
                  subjects: t.subjects,
                  city: t.city,
                  price: t.price,
                  rating: t.rating,
                  lessonsCount: t.lessonsCount,
                  freeFirstLesson: bookingsProvider.isFreeFirstFor(
                    teacherOffersFree: t.freeFirstLesson,
                    teacherId: t.id,
                    studentId: userId,
                  ),
                  inPerson: t.inPerson,
                  online: t.online,
                  onTap: () {
                    viewedProvider.addViewedTeacher(teacherId: t.id);
                    Navigator.pushNamed(
                      context,
                      TeacherDetailsScreen.routeName,
                      arguments: t.id,
                    );
                  },
                  onBook: () => SlotPickerSheet.show(context, t),
                );
              },
            ),
    );
  }
}