import 'package:flutter/material.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';

class TeacherCard extends StatelessWidget {
  const TeacherCard({
    super.key,
    required this.name,
    required this.subjects,
    required this.city,
    required this.price,
    required this.rating,
    required this.lessonsCount,
    this.freeFirstLesson = false,
    this.online = false,
    this.inPerson = true,
    this.onTap,
    this.onBook,
  });

  final String name;
  final List<String> subjects;
  final String city;
  final int price;
  final double rating;
  final int lessonsCount;
  final bool freeFirstLesson;
  final bool online;
  final bool inPerson;
  final VoidCallback? onTap;
  final VoidCallback? onBook;

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String get _formattedPrice {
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
              // Avatar, ime i ocena
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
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
                          label: name,
                          fontSize: 16,
                          color: AppColors.primary,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                size: 15, color: Color(0xFFC9A96E)),
                            const SizedBox(width: 3),
                            SubtitleTextWidget(
                              label: lessonsCount == 0
                                  ? "Novi profesor"
                                  : "${rating.toStringAsFixed(1).replaceAll('.', ',')} · $lessonsCount časova",
                              fontSize: 12,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Predmeti i oznaka za besplatan prvi čas
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ...subjects.map((s) => _Tag(label: s)),
                  if (freeFirstLesson)
                    const _Tag(label: "Prvi čas besplatan", highlighted: true),
                ],
              ),
              const SizedBox(height: 10),

              // Grad i online
              Row(
                children: [
                  if (inPerson) ...[
                    const Icon(Icons.location_on_outlined,
                        size: 15, color: AppColors.textMuted),
                    const SizedBox(width: 3),
                    SubtitleTextWidget(label: city, fontSize: 12),
                    const SizedBox(width: 12),
                  ],
                  if (online) ...[
                    const Icon(Icons.videocam_outlined,
                        size: 15, color: AppColors.textMuted),
                    const SizedBox(width: 3),
                    SubtitleTextWidget(
                      label: inPerson ? "Online" : "Samo online",
                      fontSize: 12,
                    ),
                  ],
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: AppColors.border),
              ),

              // Cena i dugme
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: "$_formattedPrice RSD",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                          const TextSpan(
                            text: " / čas",
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: onBook ?? onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Zakaži",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, this.highlighted = false});
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primaryTint : AppColors.background,
        borderRadius: BorderRadius.circular(6),
        border: highlighted ? null : Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: highlighted ? AppColors.onPrimaryTint : AppColors.textDark,
        ),
      ),
    );
  }
}