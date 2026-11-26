import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/shared/widgets/atoms/app_icon.dart';

class WhatsappConnectedMarkSection extends StatelessWidget {
  const WhatsappConnectedMarkSection({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.72, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: const CircleAvatar(
        radius: AppSpacing.appBarHeight / 2,
        backgroundColor: AppColors.successTint,
        child: AppIcon(
          AppIcons.check,
          color: AppColors.successInk,
        ),
      ),
    ),
  );
}
