import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/auth/state/password_reset_view.dart';
import 'package:laurum/features/auth/widgets/auth_trust_section.dart';
import 'package:laurum/features/auth/widgets/password_reset_steps_section.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/atoms/app_text_field.dart';
import 'package:laurum/shared/widgets/molecules/banner_message.dart';
import 'package:laurum/shared/widgets/molecules/inline_link_row.dart';
import 'package:laurum/shared/widgets/molecules/labeled_field.dart';
import 'package:laurum/shared/widgets/organisms/auth_card.dart';

/// Email stage of frame `LAURUM · Lupa Password`.
class PasswordResetSection extends StatelessWidget {
  const PasswordResetSection({
    required this.data,
    required this.onEmail,
    required this.onSubmit,
    required this.onSignIn,
    super.key,
  });

  final PasswordResetView data;
  final ValueChanged<String> onEmail;
  final VoidCallback onSubmit, onSignIn;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AuthCard(
        children: [
          LabeledField(
            label: 'Email',
            errorText: data.emailError,
            child: AppTextField(
              label: 'Email',
              value: data.email,
              hint: 'nama@email.com',
              leadingIcon: AppIcons.mail,
              selectAllOnFocus: true,
              enabled: !data.busy,
              keyboardType: TextInputType.emailAddress,
              onChanged: onEmail,
            ),
          ),
          const BannerMessage(
            message: 'Kode 6 digit akan dikirim ke email ini.',
          ),
          if (data.error != null)
            BannerMessage(
              message: data.error!,
              variant: BannerMessageVariant.error,
            ),
          AppButton(
            data.remaining > 0 ? 'Kirim ulang (${data.remaining} dtk)' : 'Kirim kode',
            icon: AppIcons.send,
            iconPlacement: AppButtonIconPlacement.trailing,
            busy: data.busy,
            onPressed: data.busy || data.remaining > 0 ? null : onSubmit,
          ),
          InlineLinkRow(
            question: 'Ingat password?',
            action: 'Masuk',
            onTap: data.busy ? null : onSignIn,
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.xlarge),
      const PasswordResetStepsSection(),
      const SizedBox(height: AppSpacing.xxlarge),
      const AuthTrustSection(text: 'Kode dikirim hanya ke email terdaftar'),
    ],
  );
}
