import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/screens/inner_screen/teacher_details.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/empty_state.dart';

class AdminOffersScreen extends StatelessWidget {
  const AdminOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teachersProvider = Provider.of<TeachersProvider>(context);
    final teachers = teachersProvider.newestTeachers;

    return Scaffold(
      appBar: AppBar(title: const Text("Ponude profesora")),
      body: teachers.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.co_present_outlined,
              title: "Nema ponuda",
              subtitle: "Ovde će se pojaviti ponude profesora.",
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: teachers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final t = teachers[index];
                return Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pushNamed(
                      context,
                      TeacherDetailsScreen.routeName,
                      arguments: t.id,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  t.subjects.join(", "),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  "${t.price} RSD · ${t.inPerson ? t.city : "Samo online"} · ${t.hours.length} termina",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: "Ukloni ponudu",
                            icon: const Icon(Icons.delete_outline_rounded,
                                color: AppColors.error),
                            onPressed: () {
                              MyAppFunctions.showErrorOrWarningDialog(
                                context: context,
                                isError: false,
                                subtitle:
                                    "Ukloniti ponudu profesora ${t.name}? Profil više neće biti vidljiv učenicima.",
                                confirmText: "Ukloni",
                                fct: () => teachersProvider.removeTeacher(t.id),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}