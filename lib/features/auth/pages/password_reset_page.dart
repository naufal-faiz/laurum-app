import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/auth/state/password_reset.dart';
import 'package:laurum/features/auth/state/recovery_code_draft.dart';
import 'package:laurum/features/auth/widgets/password_reset_hero_section.dart';
import 'package:laurum/features/auth/widgets/password_reset_section.dart';
import 'package:laurum/features/auth/widgets/recovery_code_section.dart';
import 'package:laurum/features/auth/widgets/recovery_help_section.dart';
import 'package:laurum/shared/widgets/templates/auth_scaffold.dart';

class PasswordResetPage extends ConsumerWidget {
  const PasswordResetPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(passwordResetProvider);
    final code = ref.watch(recoveryCodeDraftProvider);
    final controller = ref.read(passwordResetProvider.notifier);
    final draft = ref.read(recoveryCodeDraftProvider.notifier);
    void goSignIn() => context.go('/masuk');
    void editEmail() {
      draft.clear();
      controller.editEmail();
    }

    void submitEmail() {
      draft.clear();
      controller.submit();
    }

    return AuthScaffold(
      hero: PasswordResetHeroSection(
        sent: data.sent,
        onBack: data.busy
            ? null
            : data.sent
            ? editEmail
            : goSignIn,
      ),
      contentTop: 220,
      background: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xlarge),
        child: data.sent
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RecoveryCodeSection(
                    data: data,
                    code: code,
                    onCode: draft.set,
                    onVerify: () {
                      controller.code(code);
                      controller.verify();
                    },
                    onEditEmail: editEmail,
                  ),
                  const SizedBox(height: AppSpacing.xlarge),
                  RecoveryHelpSection(
                    data: data,
                    onResend: () async {
                      if (await controller.submit() && context.mounted) {
                        draft.clear();
                        controller.code('');
                      }
                    },
                  ),
                ],
              )
            : PasswordResetSection(
                data: data,
                onEmail: controller.email,
                onSubmit: submitEmail,
                onSignIn: goSignIn,
              ),
      ),
    );
  }
}
