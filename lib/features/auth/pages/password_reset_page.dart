import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laurum/features/auth/state/password_reset.dart';
import 'package:laurum/features/auth/widgets/password_reset_section.dart';
import 'package:laurum/features/auth/widgets/recovery_code_section.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/molecules/app_bar_sub.dart';
import 'package:laurum/shared/widgets/templates/form_scaffold.dart';

class PasswordResetPage extends ConsumerWidget {
  const PasswordResetPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(passwordResetProvider);
    final controller = ref.read(passwordResetProvider.notifier);
    return FormScaffold(
      title: data.sent ? 'Verifikasi kode' : 'Lupa password',
      subtitle: data.sent ? 'Masukkan kode dari email' : null,
      appBarVariant: AppBarSubVariant.detail,
      backLabel: data.sent ? 'Ganti email' : 'Kembali ke Masuk',
      onBack: data.busy
          ? null
          : data.sent
          ? controller.editEmail
          : () => context.go('/masuk'),
      footer: AppButton(
        data.sent
            ? 'Verifikasi'
            : data.remaining > 0
            ? 'Kirim ulang (${data.remaining} dtk)'
            : 'Kirim kode',
        busy: data.busy,
        onPressed: data.busy
            ? null
            : data.sent
            ? controller.verify
            : data.remaining > 0
            ? null
            : controller.submit,
      ),
      body: data.sent
          ? RecoveryCodeSection(
              data: data,
              onCode: controller.code,
              onResend: controller.submit,
              onEditEmail: controller.editEmail,
            )
          : PasswordResetSection(data: data, onEmail: controller.email),
    );
  }
}
