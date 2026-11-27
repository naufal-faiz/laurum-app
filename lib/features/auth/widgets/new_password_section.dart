import 'package:flutter/material.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/auth/state/auth_form_view.dart';
import 'package:laurum/features/auth/widgets/auth_trust_section.dart';
import 'package:laurum/features/auth/widgets/new_password_card_section.dart';
import 'package:laurum/features/auth/widgets/password_rules_section.dart';

class NewPasswordSection extends StatelessWidget {
  const NewPasswordSection({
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NewPasswordCardSection(
        data: data,
        onPassword: onPassword,
        onConfirmation: onConfirmation,
        onToggle: onToggle,
        onSubmit: onSubmit,
        onContinue: onContinue,
        onSignIn: onSignIn,
      ),
      const SizedBox(height: AppSpacing.largeX),
      const PasswordRulesSection(),
      const SizedBox(height: AppSpacing.xxlarge),
      const AuthTrustSection(
        text: 'Password baru langsung aktif setelah disimpan',
      ),
    ],
  );
}
