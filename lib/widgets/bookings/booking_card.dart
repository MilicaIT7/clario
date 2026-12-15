import 'package:flutter/material.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.teacherName,
    required this.subject,
    required this.date,
    required this.durationMinutes,
    required this.online,
    required this.price,
    required this.status,
    this.location,
    this.hasMaterial = false,
    this.onTap,
    this.onCancel,
  });

  final String teacherName;
  final String subject;
  final DateTime date;
  final int durationMinutes;
  final bool online;
  final String? location;
  final int price; // 0 = besplatan čas
  final String status; // "Zakazan", "Održan", "Otkazan"
  final bool hasMaterial;
  final VoidCallback? onTap;
  final VoidCallback? onCancel; // ako postoji, prikazuje se "Otkaži čas"

  static const List<String> _days = [
    "Pon", "Uto", "Sre", "Čet", "Pet", "Sub", "Ned"
  ];

  String get _initials {
    final parts = teacherName.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String get _dateText =>
      "${_days[date.weekday - 1]}, ${_two(date.day)}.${_two(date.month)}.";

  String get _timeText {
    final end = date.add(Duration(minutes: durationMinutes));
    return "${_two(date.hour)}:${_two(date.minute)} – ${_two(end.hour)}:${_two(end.minute)}";
  }

  Color get _statusBg {
    switch (status) {
      case "Održan":
        return const Color(0xFFE6F0E9);
      case "Otkazan":
        return const Color(0xFFF6E3E1);
      default:
        return AppColors.primaryTint;
    }
  }

  Color get _statusText {
    switch (status) {
      case "Održan":
        return const Color(0xFF3F6B4E);
      case "Otkazan":
        return const Color(0xFF9A3B33);
      default:
        return AppColors.onPrimaryTint;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profesor, predmet i status
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primaryTint,
                    child: Text(
                      _initials,
                      style: const TextStyle(
                        color: AppColors.onPrimaryTint,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TitleTextWidget(
                          label: teacherName,
                          fontSize: 15,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 2),
                        SubtitleTextWidget(label: subject, fontSize: 13),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _statusText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Datum i vreme
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 15, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      _dateText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(Icons.schedule_rounded,
                        size: 15, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      _timeText,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Mesto, cena i materijal
              Row(
                children: [
                  Icon(
                    online
                        ? Icons.videocam_outlined
                        : Icons.location_on_outlined,
                    size: 15,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: SubtitleTextWidget(
                      label: online ? "Online čas" : (location ?? "Uživo"),
                      fontSize: 12,
                      maxLines: 1,
                    ),
                  ),
                  if (hasMaterial) ...[
                    const Icon(Icons.attach_file_rounded,
                        size: 15, color: AppColors.primary),
                    const SizedBox(width: 2),
                    const Text(
                      "Materijal",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    price == 0 ? "Besplatno" : "$price RSD",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),

              // Otkazivanje (samo za predstojeće časove)
              if (onCancel != null) ...[
                const SizedBox(height: 8),
                const Divider(height: 1, color: AppColors.border),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onCancel,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF9A3B33),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text("Otkaži čas"),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}