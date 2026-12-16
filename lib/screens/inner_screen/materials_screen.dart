import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/screens/inner_screen/booking_details.dart';
import 'package:clario/widgets/empty_state.dart';

class MaterialsScreen extends StatelessWidget {
  static const routeName = "/MaterialsScreen";
  const MaterialsScreen({super.key});

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).getUser;
    final items =
        Provider.of<BookingsProvider>(context).materialsFor(user?.id);

    return Scaffold(
      appBar: AppBar(title: const Text("Nastavni materijali")),
      body: items.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.menu_book_outlined,
              title: "Još nema materijala",
              subtitle: "Materijali sa održanih časova pojaviće se ovde.",
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final b = items[index];
                return Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pushNamed(
                      context,
                      BookingDetailsScreen.routeName,
                      arguments: b.id,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.description_outlined,
                                color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.subject,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "${b.teacherName} · ${_two(b.date.day)}.${_two(b.date.month)}.",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: "Otvori materijal",
                            icon: const Icon(Icons.open_in_new_rounded,
                                color: AppColors.primary),
                            onPressed: () => launchUrl(
                              Uri.parse(b.materialUrl!),
                              mode: LaunchMode.externalApplication,
                            ),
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