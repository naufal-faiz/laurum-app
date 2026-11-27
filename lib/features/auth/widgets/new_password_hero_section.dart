import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_hero_text_styles.dart';
import 'package:laurum/shared/widgets/molecules/auth_hero_illustration.dart';
import 'package:laurum/shared/widgets/organisms/auth_hero.dart';

/// Hero of frame `LAURUM · Password Baru`: back button + 100 dp lock badge.
class NewPasswordHeroSection extends StatelessWidget {
  const NewPasswordHeroSection({required this.onBack, super.key});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => AuthHero(
    height: 240,
    title: 'Password Baru',
    subtitle: 'Buat password baru untuk akunmu',
    subtitleStyle: AppHeroTextStyles.compactSubtitle,
    onBack: onBack,
    illustration: const AuthHeroIllustration(icon: AppIcons.lock),
  );
}
