import 'package:flutter/material.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/auth/state/auth_form_view.dart';
import 'package:laurum/features/auth/widgets/auth_password_field_section.dart';

class AuthPasswordsSection extends StatelessWidget {
  const AuthPasswordsSection({
    required this.visibleSecrets,
    required this.busy,
    required this.onPassword,
    required this.onToggle,
    this.onCurrent,
    this.onConfirmation,
    this.errors = const {},
    this.passwordLabel,
    super.key,
  });
  final bool busy;
  final Set<AuthSecret> visibleSecrets;
  final ValueChanged<String> onPassword;
  final ValueChanged<String>? onCurrent, onConfirmation;
  final ValueChanged<AuthSecret> onToggle;
  final Map<String, String> errors;
  final String? passwordLabel;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.cardGap,
    children: [
      if (onCurrent != null)
        AuthPasswordFieldSection(
          label: 'Password lama',
          visible: visibleSecrets.contains(AuthSecret.current),
          onToggle: () => onToggle(AuthSecret.current),
          busy: busy,
          error: errors['current'],
          onPassword: onCurrent!,
        ),
      AuthPasswordFieldSection(
        label: passwordLabel ?? (onCurrent == null ? 'Password' : 'Password baru'),
        visible: visibleSecrets.contains(AuthSecret.password),
        onToggle: () => onToggle(AuthSecret.password),
        busy: busy,
        error: errors['password'],
        onPassword: onPassword,
      ),
      if (onConfirmation != null)
        AuthPasswordFieldSection(
          label: 'Konfirmasi password',
          visible: visibleSecrets.contains(AuthSecret.confirmation),
          onToggle: () => onToggle(AuthSecret.confirmation),
          busy: busy,
          error: errors['confirmation'],
          onPassword: onConfirmation!,
        ),
    ],
  );
}
