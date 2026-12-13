import 'package:flutter/material.dart';
import 'package:clario/consts/app_colors.dart';

class LabelTextWidget extends StatelessWidget {
  const LabelTextWidget({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        letterSpacing: 1.4,
        color: AppColors.textMuted,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}