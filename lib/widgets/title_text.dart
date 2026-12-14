import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:clario/consts/app_colors.dart';

class TitleTextWidget extends StatelessWidget {
  const TitleTextWidget({
    super.key,
    required this.label,
    this.fontSize = 20,
    this.color,
    this.maxLines,
  });

  final String label;
  final double fontSize;
  final Color? color;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.playfairDisplay(
        fontSize: fontSize,
        color: color ?? AppColors.textDark,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}