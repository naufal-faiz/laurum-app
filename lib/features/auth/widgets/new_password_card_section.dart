import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/features/auth/state/auth_form_view.dart';
import 'package:laurum/features/auth/widgets/auth_password_field_section.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/molecules/banner_message.dart';
import 'package:laurum/shared/widgets/molecules/inline_link_row.dart';
import 'package:laurum/shared/widgets/organisms/auth_card.dart';

/// White form card of frame `LAURUM · Password Baru`.
class NewPasswordCardSection extends StatelessWidget {
  const NewPasswordCardSection({
    required this.data,
    required this.onPassword,
    required this.onConfirmation,
    required this.onToggle,
    required this.onSubmit,
    required this.onContinue,
    required this.onSignIn,
    super.key,
  });

  final AuthFormView data;
  final ValueChanged<String> onPassword, onConfirmation;
  final VoidCallback onToggle, onSubmit, onContinue, onSignIn;

  @override
  Widget build(BuildContext context) => AuthCard(
    children: [
      if (data.done)
        const BannerMessage(message: 'Password berhasil diperbarui')
      else ...[
        AuthPasswordFieldSection(
          hint: 'Minimal 8 karakter',
          visible: data.visible,
          busy: data.busy,
          error: data.errors['password'],
          onPassword: onPassword,
          onToggle: onToggle,
          textInputAction: TextInputAction.next,
        ),
        AuthPasswordFieldSection(
          label: 'Konfirmasi password',
          hint: 'Ulangi password',
          visible: data.visible,
          busy: data.busy,
          error: data.errors['confirmation'],
          onPassword: onConfirmation,
          onToggle: onToggle,
        ),
        if (data.error != null)
          BannerMessage(
            message: data.error!,
            variant: BannerMessageVariant.error,
          ),
      ],
      AppButton(
        data.done ? 'Lanjut' : 'Simpan password',
        icon: data.done ? null : AppIcons.check,
        busy: data.busy,
        onPressed: data.busy
            ? null
            : data.done
            ? onContinue
            : onSubmit,
      ),
      InlineLinkRow(
        question: 'Sudah selesai?',
        action: 'Masuk',
        onTap: data.busy ? null : onSignIn,
      ),
    ],
  );
}
