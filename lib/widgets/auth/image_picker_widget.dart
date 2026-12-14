import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:clario/consts/app_colors.dart';

class PickImageWidget extends StatelessWidget {
  const PickImageWidget({
    super.key,
    this.imageBytes,
    required this.function,
  });

  final Uint8List? imageBytes;
  final VoidCallback function;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      height: 110,
      child: Stack(
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryTint,
              border: Border.all(color: AppColors.surface, width: 4),
              image: imageBytes == null
                  ? null
                  : DecorationImage(
                      image: MemoryImage(imageBytes!),
                      fit: BoxFit.cover,
                    ),
            ),
            child: imageBytes == null
                ? const Icon(
                    Icons.person_outline_rounded,
                    size: 48,
                    color: AppColors.primary,
                  )
                : null,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Material(
              color: AppColors.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: function,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.photo_camera_outlined,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}