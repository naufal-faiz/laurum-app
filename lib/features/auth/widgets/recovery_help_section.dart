import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/auth/state/password_reset_view.dart';
import 'package:laurum/features/auth/widgets/auth_trust_section.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/atoms/app_card.dart';
import 'package:laurum/shared/widgets/atoms/app_divider.dart';
import 'package:laurum/shared/widgets/atoms/app_icon.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';

/// Help card, resend button and trust line of frame `LAURUM · Verifikasi OTP`.
class RecoveryHelpSection extends StatelessWidget {
  const RecoveryHelpSection({
    required this.data,
    required this.onResend,
    super.key,
  });

  final PasswordResetView data;
  final VoidCallback onResend;

  static const _rows = [
    (AppIcons.time, 'Kode punya masa berlaku'),
    (AppIcons.privacy, 'Jangan bagikan kode ke siapa pun'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.mediumLarge),
        child: Column(
          children: [
            for (final (index, row) in _rows.indexed) ...[
              if (index > 0) const AppDivider(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.medium,
                ),
                child: Row(
                  spacing: AppSpacing.medium,
                  children: [
                    AppIcon(row.$1, size: 20, color: AppColors.primary),
                    Expanded(
                      child: AppText(
                        row.$2,
                        variant: AppTextVariant.caption,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.large),
      AppButton(
        'Kirim ulang kode',
        variant: AppButtonVariant.actionOutline,
        busy: data.busy,
        onPressed: data.busy || data.remaining > 0 ? null : onResend,
      ),
      const SizedBox(height: AppSpacing.xxlarge),
      const AuthTrustSection(
        text: 'Verifikasi melindungi akun & data usahamu',
      ),
    ],
  );
}
