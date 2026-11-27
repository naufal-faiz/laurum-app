import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/shared/widgets/molecules/icon_tile.dart';

/// 100 dp illustration badge of the compact auth heroes.
///
/// The frame places it at right 40 / top 100 while [AuthHero] positions its
/// illustration slot at right 28 / top 150, so the tile is nudged by tokens
/// instead of changing the shared hero API.
class AuthHeroIllustration extends StatelessWidget {
  const AuthHeroIllustration({required this.icon, super.key});

  final AppIcons icon;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(-AppSpacing.medium, -AppSpacing.touchTarget),
    child: IconTile(
      icon: icon,
      size: 100,
      iconSize: 38,
      background: AppColors.illustration,
      foreground: AppColors.surface,
    ),
  );
}
