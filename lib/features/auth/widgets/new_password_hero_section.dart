import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/shared/widgets/molecules/icon_tile.dart';
import 'package:laurum/shared/widgets/organisms/auth_hero.dart';

/// Hero of frame `LAURUM · Password Baru`: back button + 100 dp lock tile.
class NewPasswordHeroSection extends StatelessWidget {
  const NewPasswordHeroSection({required this.onBack, super.key});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => AuthHero(
    height: 240,
    title: 'Password Baru',
    subtitle: 'Buat password baru untuk akunmu',
    onBack: onBack,
    illustration: Transform.translate(
      offset: const Offset(-AppSpacing.medium, -AppSpacing.touchTarget),
      child: const IconTile(
        icon: AppIcons.lock,
        size: 100,
        iconSize: 38,
        background: AppColors.illustration,
        foreground: AppColors.surface,
      ),
    ),
  );
}
