import 'package:flutter/material.dart';
import 'package:laurum/core/theme/app_colors.dart';

/// Subtitle styles of the gradient auth heroes.
abstract final class AppHeroTextStyles {
  static const subtitle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.heroTagline,
  );
  static const compactSubtitle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AppColors.heroTagline,
  );
}
