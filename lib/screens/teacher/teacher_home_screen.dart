import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/models/booking_model.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/screens/inner_screen/booking_details.dart';
import 'package:clario/widgets/title_text.dart';

class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({super.key, required this.onOpenOffer});

  // Prebacuje na tab "Ponuda"
  final VoidCallback onOpenOffer;

  static const List<String> _days = [
    "Pon", "Uto", "Sre", "Čet", "Pet", "Sub", "Ned"
  ];

  String _two(int n) => n.toString().padLeft(2, '0');

  String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime(d.year, d.month, d.day).difference(today).inDays;
    if (diff == 0) return "Danas";
    if (diff == 1) return "Sutra";
    return _days[d.weekday - 1];
  }

  String _time(DateTime d) => "${_two(d.hour)}:${_two(d.minute)}";

  String _materialText(int n) {
    if (n % 10 == 1 && n % 100 != 11) return "$n čas čeka materijal";
    if (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 12 || n % 100 > 14)) {
      return "$n časa čekaju materijal";
    }
    return "$n časova čeka materijal";
  }

  void _openBooking(BuildContext context, BookingModel b) {
    Navigator.pushNamed(
      context,
      BookingDetailsScreen.routeName,
      arguments: b.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).getUser!;
    final bookingsProvider = Provider.of<BookingsProvider>(context);
    final teacher =
        Provider.of<TeachersProvider>(context).findById(user.teacherId ?? "");

    final upcoming = bookingsProvider.upcomingForTeacher(user.teacherId);
    final nextLesson = upcoming.isNotEmpty ? upcoming.first : null;
    final weekEnd = DateTime.now().add(const Duration(days: 7));
    final weekCount = upcoming.where((b) => b.date.isBefore(weekEnd)).length;
    final studentsCount =
        bookingsProvider.studentsCountForTeacher(user.teacherId);
    final missingMaterial =
        bookingsProvider.missingMaterialForTeacher(user.teacherId);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            // Pozdrav
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Zdravo,",
                        style: TextStyle(
                            fontSize: 14, color: AppColors.textMuted),
                      ),
                      TitleTextWidget(
                        label: user.name.split(' ').first,
                        fontSize: 26,
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primaryTint,
                  backgroundImage: user.imageBytes != null
                      ? MemoryImage(user.imageBytes!)
                      : null,
                  child: user.imageBytes == null
                      ? Text(
                          user.initials,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.onPrimaryTint,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Novi profesor bez ponude
            if (teacher == null) ...[
              _HintCard(
                icon: Icons.co_present_outlined,
                title: "Popuni svoju ponudu",
                subtitle:
                    "Dodaj predmete, cenu i termine da bi te učenici pronašli.",
                onTap: onOpenOffer,
              ),
              const SizedBox(height: 14),
            ],

            // Sledeći čas
            if (nextLesson != null)
              _NextLessonCard(
                subject: nextLesson.subject,
                studentName: nextLesson.studentName,
                when:
                    "${_dayLabel(nextLesson.date)}, ${_time(nextLesson.date)}",
                where: nextLesson.online
                    ? "Online"
                    : (nextLesson.location ?? "Uživo"),
                onTap: () => _openBooking(context, nextLesson),
              )
            else if (teacher != null)
              const _HintCard(
                icon: Icons.event_available_rounded,
                title: "Još nema zakazanih časova",
                subtitle: "Kad učenik zakaže čas, pojaviće se ovde.",
              ),
            const SizedBox(height: 12),

            // Brojčići
            Row(
              children: [
                _StatBox(value: "$weekCount", label: "ove nedelje"),
                const SizedBox(width: 8),
                _StatBox(value: "$studentsCount", label: "učenika"),
                const SizedBox(width: 8),
                _StatBox(
                  value: teacher == null || teacher.lessonsCount == 0
                      ? "–"
                      : teacher.rating.toStringAsFixed(1).replaceAll('.', ','),
                  label: "ocena",
                ),
              ],
            ),

            // Podsetnik za materijale
            if (missingMaterial.isNotEmpty) ...[
              const SizedBox(height: 12),
              Material(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _openBooking(context, missingMaterial.first),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.attach_file_rounded,
                            color: AppColors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _materialText(missingMaterial.length),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onPrimaryTint,
                                ),
                              ),
                              Text(
                                "${missingMaterial.first.studentName} · ${missingMaterial.first.subject}",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onPrimaryTint,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ),
            ],

            // Predstojeći časovi
            if (upcoming.isNotEmpty) ...[
              const SizedBox(height: 20),
              const TitleTextWidget(label: "Predstojeći časovi", fontSize: 19),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (int i = 0; i < upcoming.length && i < 4; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: AppColors.border),
                      InkWell(
                        onTap: () => _openBooking(context, upcoming[i]),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 46,
                                child: Column(
                                  children: [
                                    Text(
                                      _dayLabel(upcoming[i].date),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    Text(
                                      _time(upcoming[i].date),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      upcoming[i].studentName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    Text(
                                      "${upcoming[i].subject} · ${upcoming[i].online ? "online" : "uživo"}",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded,
                                  color: AppColors.textMuted),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // Brze akcije
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.more_time_rounded,
                    label: "Dodaj termin",
                    onTap: onOpenOffer,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.edit_outlined,
                    label: "Moja ponuda",
                    onTap: onOpenOffer,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NextLessonCard extends StatelessWidget {
  const _NextLessonCard({
    required this.subject,
    required this.studentName,
    required this.when,
    required this.where,
    required this.onTap,
  });

  final String subject;
  final String studentName;
  final String when;
  final String where;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.textDark,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "SLEDEĆI ČAS",
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.3,
                        color: Color(0xFFE3CFD6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "$subject · $studentName",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$when · $where",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFE3CFD6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HintCard extends StatelessWidget {
  const _HintCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryTint,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onPrimaryTint,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onPrimaryTint,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.arrow_forward_rounded,
                    color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}