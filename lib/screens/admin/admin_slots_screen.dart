import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/empty_state.dart';

class AdminSlotsScreen extends StatelessWidget {
  const AdminSlotsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teachersProvider = Provider.of<TeachersProvider>(context);
    final teachers = teachersProvider.getTeachers;

    return Scaffold(
      appBar: AppBar(title: const Text("Termini")),
      body: teachers.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.schedule_rounded,
              title: "Nema termina",
              subtitle: "Ovde će se pojaviti termini profesora.",
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: teachers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final t = teachers[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (t.hours.isEmpty)
                        const Text(
                          "Profesor nema termina.",
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textMuted),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: t.hours
                              .map(
                                (h) => Container(
                                  padding: const EdgeInsets.only(
                                      left: 12, top: 2, bottom: 2, right: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryTint,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        h,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.onPrimaryTint,
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        tooltip: "Ukloni termin",
                                        icon: const Icon(Icons.close_rounded,
                                            size: 16,
                                            color: AppColors.onPrimaryTint),
                                        onPressed: () {
                                          MyAppFunctions
                                              .showErrorOrWarningDialog(
                                            context: context,
                                            isError: false,
                                            subtitle:
                                                "Ukloniti termin $h kod profesora ${t.name}?",
                                            confirmText: "Ukloni",
                                            fct: () => teachersProvider
                                                .removeHour(t.id, h),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}