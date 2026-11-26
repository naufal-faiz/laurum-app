import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/auth/state/password_reset_view.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/atoms/app_card.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';
import 'package:laurum/shared/widgets/atoms/app_text_field.dart';
import 'package:laurum/shared/widgets/molecules/banner_message.dart';
import 'package:laurum/shared/widgets/molecules/inline_link.dart';

class RecoveryCodeSection extends StatelessWidget {
  const RecoveryCodeSection({
    required this.data,
    required this.onCode,
    required this.onResend,
    required this.onEditEmail,
    super.key,
  });

  final PasswordResetView data;
  final ValueChanged<String> onCode;
  final VoidCallback onResend, onEditEmail;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.cardGap,
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.cardGap,
          children: [
            const AppText('Jika email terdaftar, kode dikirim ke'),
            AppText(data.email.trim(), variant: AppTextVariant.bodyStrong),
            AppTextField(
              label: 'Kode verifikasi',
              hint: 'Kode dari email',
              enabled: !data.busy,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              onChanged: onCode,
            ),
            AppButton(
              data.remaining > 0 ? 'Kirim ulang (${data.remaining} dtk)' : 'Kirim ulang kode',
              variant: AppButtonVariant.actionOutline,
              onPressed: data.busy || data.remaining > 0 ? null : onResend,
            ),
            InlineLink('Ganti email', onTap: data.busy ? null : onEditEmail),
          ],
        ),
      ),
      if (data.error != null)
        BannerMessage(message: data.error!, variant: BannerMessageVariant.error),
      const AppText('Jangan bagikan kode ke siapa pun.', variant: AppTextVariant.label),
    ],
  );
}
