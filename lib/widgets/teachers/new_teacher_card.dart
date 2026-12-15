import 'package:flutter/material.dart';
import 'package:clario/consts/app_colors.dart';

class NewTeacherCard extends StatelessWidget {
  const NewTeacherCard({
    super.key,
    required this.name,
    required this.subject,
    required this.price,
    this.freeFirstLesson = false,
    this.onTap,
  });

  final String name;
  final String subject;
  final int price;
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
          width: 150,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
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
              const SizedBox(height: 10),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subject,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const Spacer(),
              freeFirstLesson
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        "Prvi čas besplatan",
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.onPrimaryTint,
                        ),
                      ),
                    )
                  : Text(
                      "$price RSD",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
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