import 'package:flutter/material.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_radius.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/shared/widgets/atoms/app_card.dart';
import 'package:laurum/shared/widgets/atoms/app_divider.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';

/// "CARA RESET PASSWORD" numbered guide under the Lupa Password card.
class PasswordResetStepsSection extends StatelessWidget {
  const PasswordResetStepsSection({super.key});

  static const _steps = [
    ('Masukkan email terdaftar', 'Email yang kamu pakai saat mendaftar'),
    ('Cek kode di inbox', 'Kode 6 digit dari Laurum'),
    ('Buat password baru', 'Gunakan kombinasi yang kuat'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const AppText(
        'CARA RESET PASSWORD',
        variant: AppTextVariant.label,
        color: AppColors.ink3,
      ),
      const SizedBox(height: AppSpacing.xsmall),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.mediumLarge),
        child: Column(
          children: [
            for (final (index, step) in _steps.indexed) ...[
              if (index > 0) const AppDivider(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.medium,
                ),
                child: Row(
                  spacing: AppSpacing.medium,
                  children: [
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: AppRadius.chip,
                      ),
                      child: SizedBox.square(
                        dimension: 28,
                        child: Center(
                          child: AppText(
                            '${index + 1}',
                            variant: AppTextVariant.label,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            step.$1,
                            variant: AppTextVariant.bodyStrong,
                          ),
                          AppText(
                            step.$2,
                            variant: AppTextVariant.caption,
                            color: AppColors.ink3,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}
