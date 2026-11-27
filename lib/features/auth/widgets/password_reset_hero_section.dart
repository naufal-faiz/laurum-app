import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_hero_text_styles.dart';
import 'package:laurum/shared/widgets/molecules/auth_hero_illustration.dart';
import 'package:laurum/shared/widgets/organisms/auth_hero.dart';

/// Hero shared by frames `LAURUM · Lupa Password` and `LAURUM · Verifikasi OTP`.
class PasswordResetHeroSection extends StatelessWidget {
  const PasswordResetHeroSection({
    required this.sent,
    required this.onBack,
    super.key,
  });

  final bool sent;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => AuthHero(
    height: 240,
    title: sent ? 'Verifikasi Kode' : 'Lupa Password',
    subtitle: sent
        ? 'Masukkan 6 digit yang dikirim ke emailmu'
        : 'Kami akan kirim kode verifikasi ke emailmu',
    subtitleStyle: AppHeroTextStyles.compactSubtitle,
    onBack: onBack,
    illustration: AuthHeroIllustration(
      icon: sent ? AppIcons.mail : AppIcons.key,
    ),
  );
}
