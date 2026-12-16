import 'package:flutter/material.dart';
import 'package:clario/consts/app_colors.dart';

class TeacherListTile extends StatelessWidget {
  const TeacherListTile({
    super.key,
    required this.name,
    required this.subject,
    required this.price,
    required this.rating,
    this.freeFirstLesson = false,
    this.onTap,
  });

  final String name;
  final String subject;
  final int price;
  final double rating;
  final bool freeFirstLesson;
  final VoidCallback? onTap;

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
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
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primaryTint,
                child: Text(
                  _initials,
                  style: const TextStyle(
                    fontSize: 13,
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
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      freeFirstLesson
                          ? "$subject · prvi čas besplatan"
                          : "$subject · $price RSD",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.star_rounded,
                  size: 16, color: Color(0xFFC9A96E)),
              const SizedBox(width: 2),
              Text(
                rating == 0
                    ? "Novo"
                    : rating.toStringAsFixed(1).replaceAll('.', ','),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}