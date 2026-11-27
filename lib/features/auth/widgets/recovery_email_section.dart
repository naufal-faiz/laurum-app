import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_radius.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/shared/widgets/atoms/app_icon.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';

/// "Kode dikirim ke" email chip of frame `LAURUM · Verifikasi OTP`.
class RecoveryEmailSection extends StatelessWidget {
  const RecoveryEmailSection({required this.email, super.key});

  final String email;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surfaceLow,
      borderRadius: AppRadius.action,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Row(
        spacing: AppSpacing.medium,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: AppRadius.buttonSmall,
            ),
            child: SizedBox.square(
              dimension: 40,
              child: Center(
                child: AppIcon(
                  AppIcons.mail,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  'Kode dikirim ke',
                  variant: AppTextVariant.caption,
                  color: AppColors.ink3,
                ),
                AppText(
                  email.trim(),
                  variant: AppTextVariant.bodyStrong,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
