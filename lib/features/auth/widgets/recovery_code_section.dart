import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/auth/state/password_reset_view.dart';
import 'package:laurum/features/auth/widgets/recovery_email_section.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/atoms/app_code_boxes.dart';
import 'package:laurum/shared/widgets/atoms/app_icon.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';
import 'package:laurum/shared/widgets/atoms/app_text_field.dart';
import 'package:laurum/shared/widgets/molecules/banner_message.dart';
import 'package:laurum/shared/widgets/molecules/inline_link_row.dart';
import 'package:laurum/shared/widgets/organisms/auth_card.dart';

/// Card of frame `LAURUM · Verifikasi OTP`.
class RecoveryCodeSection extends StatelessWidget {
  const RecoveryCodeSection({
    required this.data,
    required this.code,
    required this.onCode,
    required this.onVerify,
    required this.onEditEmail,
    super.key,
  });

  final PasswordResetView data;
  final String code;
  final ValueChanged<String> onCode;
  final VoidCallback onVerify, onEditEmail;

  @override
  Widget build(BuildContext context) {
    final minutes = (data.remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (data.remaining % 60).toString().padLeft(2, '0');
    return AuthCard(
      children: [
        RecoveryEmailSection(email: data.email),
        Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: 0,
              alwaysIncludeSemantics: true,
              child: AppTextField(
                label: 'Kode verifikasi',
                value: code,
                obscureText: true,
                enabled: !data.busy,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(8),
                ],
                onChanged: onCode,
              ),
            ),
            ExcludeSemantics(
              child: IgnorePointer(child: AppCodeBoxes(code: code)),
            ),
          ],
        ),
        if (data.remaining > 0)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(AppIcons.time, size: 14, color: AppColors.ink3),
              const SizedBox(width: AppSpacing.xsmall),
              Flexible(
                child: AppText(
                  'Kirim ulang kode dalam $minutes:$seconds',
                  variant: AppTextVariant.caption,
                  color: AppColors.ink3,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        if (data.error != null)
          BannerMessage(
            message: data.error!,
            variant: BannerMessageVariant.error,
          ),
        AppButton(
          'Verifikasi',
          icon: AppIcons.check,
          busy: data.busy,
          onPressed: data.busy ? null : onVerify,
        ),
        InlineLinkRow(
          question: 'Salah email?',
          action: 'Ganti email',
          onTap: data.busy ? null : onEditEmail,
        ),
      ],
    );
  }
}
