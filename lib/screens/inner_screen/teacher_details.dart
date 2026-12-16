import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/widgets/bookings/slot_picker_sheet.dart';
import 'package:clario/widgets/empty_state.dart';
import 'package:clario/widgets/label_text.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/user_provider.dart';

class TeacherDetailsScreen extends StatelessWidget {
  static const routeName = "/TeacherDetailsScreen";
  const TeacherDetailsScreen({super.key});

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String _formatPrice(int price) {
    final s = price.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final teacherId = ModalRoute.of(context)!.settings.arguments as String;
    final teachersProvider =
        Provider.of<TeachersProvider>(context, listen: false);
    final t = teachersProvider.findById(teacherId);

    if (t == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateWidget(
          icon: Icons.person_off_outlined,
          title: "Profesor nije pronađen",
          subtitle: "Možda je profil uklonjen.",
        ),
      );
    }
    final userId = Provider.of<UserProvider>(context).getUser?.id;
    final isFree = Provider.of<BookingsProvider>(context).isFreeFirstFor(
      teacherOffersFree: t.freeFirstLesson,
      teacherId: t.id,
      studentId: userId,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Profil profesora")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Zaglavlje
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: AppColors.primaryTint,
                  child: Text(
                    _initials(t.name),
                    style: const TextStyle(
                      fontSize: 28,
                      color: AppColors.onPrimaryTint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TitleTextWidget(label: t.name, fontSize: 26),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star_rounded,
                        size: 18, color: Color(0xFFC9A96E)),
                    const SizedBox(width: 4),
                    SubtitleTextWidget(
                      label: t.lessonsCount == 0
                          ? "Novi profesor na Clariju"
                          : "${t.rating.toStringAsFixed(1).replaceAll('.', ',')} · ${t.lessonsCount} održanih časova",
                      fontSize: 13,
                    ),
                  ],
                ),
                if (isFree) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.card_giftcard_rounded,
                            size: 15, color: AppColors.onPrimaryTint),
                        SizedBox(width: 6),
                        Text(
                          "Prvi čas besplatan",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onPrimaryTint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Osnovne informacije
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.payments_outlined,
                  label: "Cena časa",
                  value: "${_formatPrice(t.price)} RSD",
                ),
                const Divider(height: 22, color: AppColors.border),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: "Grad",
                  value: t.inPerson ? t.city : "Samo online",
                ),
                const Divider(height: 22, color: AppColors.border),
                _InfoRow(
                  icon: Icons.co_present_outlined,
                  label: "Način održavanja",
                  value: t.inPerson && t.online
                      ? "Uživo i online"
                      : t.online
                          ? "Online"
                          : "Uživo",
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Predmeti
          const LabelTextWidget(label: "Predmeti"),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: t.subjects
                .map(
                  (s) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      s,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 22),

          // O profesoru
          const LabelTextWidget(label: "O meni"),
          const SizedBox(height: 10),
          Text(
            t.bio,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 22),

          // Satnice
          const LabelTextWidget(label: "Uobičajeni termini"),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: t.hours
                .map(
                  (h) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      h,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onPrimaryTint,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),

      // Donja traka sa cenom i dugmetom
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SubtitleTextWidget(label: "Cena", fontSize: 12),
                    Text(
                      isFree
                          ? "Prvi čas besplatan"
                          : "${_formatPrice(t.price)} RSD",
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => SlotPickerSheet.show(context, t),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Zakaži čas",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}