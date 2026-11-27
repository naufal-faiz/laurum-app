import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_dimensions.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/shared/widgets/atoms/app_card.dart';
import 'package:laurum/shared/widgets/atoms/app_icon.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';

/// Static "strong password" guidance card of frame `LAURUM · Password Baru`.
class PasswordRulesSection extends StatelessWidget {
  const PasswordRulesSection({super.key});

  static const _rules = [
    'Minimal 8 karakter',
    'Kombinasi huruf besar, kecil & angka',
    'Hindari tanggal lahir atau nama',
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppText(
        'PASSWORD YANG KUAT',
        variant: AppTextVariant.label,
        color: AppColors.ink3,
      ),
      const SizedBox(height: AppSpacing.xsmall),
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final rule in _rules)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.mediumLarge,
                  vertical: AppSpacing.small,
                ),
                child: Row(
                  children: [
                    const AppIcon(
                      AppIcons.check,
                      size: AppDimensions.iconTiny,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: AppText(rule, variant: AppTextVariant.caption),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
