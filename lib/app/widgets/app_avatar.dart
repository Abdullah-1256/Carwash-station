import 'dart:typed_data';

import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.name,
    super.key,
    this.imageBytes,
    this.imageUrl = '',
    this.size = AppDimensions.spacing48,
  });

  final String name;
  final Uint8List? imageBytes;
  final String imageUrl;
  final double size;

  /// Builds a circular avatar with image and initials fallback.
  @override
  Widget build(BuildContext context) {
    if (imageBytes != null) {
      return ClipOval(
        child: Image.memory(
          imageBytes!,
          width: size.w,
          height: size.w,
          fit: BoxFit.cover,
        ),
      );
    }

    if (imageUrl.isNotEmpty) {
      return SizedBox(
        width: size.w,
        height: size.w,
        child: AppImage(
          imageUrl: imageUrl,
          borderRadius: BorderRadius.circular(size.r),
        ),
      );
    }

    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    final String initials = parts.isEmpty
        ? '?'
        : parts.take(2).map((String part) => part.substring(0, 1)).join();

    return Container(
      width: size.w,
      height: size.w,
      decoration: const BoxDecoration(
        color: AppColors.primaryLight,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials.toUpperCase(),
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(color: AppColors.primary),
      ),
    );
  }
}
