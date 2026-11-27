import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/auth/state/auth_form.dart';
import 'package:laurum/features/auth/state/auth_form_view.dart';
import 'package:laurum/features/auth/state/auth_session.dart';
import 'package:laurum/features/auth/widgets/new_password_hero_section.dart';
import 'package:laurum/features/auth/widgets/new_password_section.dart';
import 'package:laurum/shared/widgets/templates/auth_scaffold.dart';

class NewPasswordPage extends ConsumerWidget {
  const NewPasswordPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(authFormProvider(AuthFormKind.recovery));
    final controller = ref.read(
      authFormProvider(AuthFormKind.recovery).notifier,
    );
    Future<void> leave() async {
      await ref.read(authSessionProvider.notifier).signOut();
      if (context.mounted) context.go('/masuk');
    }

    return AuthScaffold(
      hero: NewPasswordHeroSection(onBack: form.busy ? null : leave),
      contentTop: 220,
      background: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xlarge),
        child: NewPasswordSection(
          data: form,
          onPassword: (value) => controller.secret(AuthSecret.password, value),
          onConfirmation: (value) => controller.secret(AuthSecret.confirmation, value),
          onToggle: controller.toggleVisible,
          onSubmit: controller.submit,
          onContinue: () => context.go('/beranda'),
          onSignIn: leave,
        ),
      ),
    );
  }
}
