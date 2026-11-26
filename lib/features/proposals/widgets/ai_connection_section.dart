import 'package:flutter/material.dart';
import 'package:laurum/core/formatters/formatters.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/shared/widgets/atoms/app_badge.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/atoms/app_card.dart';
import 'package:laurum/shared/widgets/atoms/app_icon_button.dart';
import 'package:laurum/shared/widgets/atoms/app_loader.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';
import 'package:laurum/shared/widgets/molecules/banner_message.dart';
import 'package:laurum/shared/widgets/molecules/section_header.dart';

class AiConnectionSection extends StatelessWidget {
  const AiConnectionSection({
    required this.connected,
    required this.phone,
    required this.onConnect,
    required this.onDisconnect,
    required this.onCheck,
    this.checking = false,
    super.key,
  });
  final bool connected;
  final bool checking;
  final String phone;
  final VoidCallback onConnect, onDisconnect, onCheck;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.cardGap,
    children: [
      const SectionHeader(title: 'WhatsApp'),
      if (!connected)
        const BannerMessage(
          message: 'WhatsApp terputus. Pembacaan pesan dijeda.',
          variant: BannerMessageVariant.warning,
        ),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.cardGap,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AppBadge(
                connected ? 'Terhubung' : 'Terputus',
                variant: connected ? AppBadgeVariant.siap : AppBadgeVariant.dibatalkan,
              ),
            ),
            if (connected && phone.isNotEmpty) ...[
              const AppText(
                'Nomor WhatsApp terhubung',
                variant: AppTextVariant.caption,
                color: AppColors.ink3,
              ),
              AppText(Formatters.telepon(phone), variant: AppTextVariant.bodyStrong),
            ],
            if (connected)
              Row(
                spacing: AppSpacing.small,
                children: [
                  Expanded(
                    child: AppButton(
                      'Putuskan koneksi',
                      variant: AppButtonVariant.destructiveOutline,
                      onPressed: checking ? null : onDisconnect,
                    ),
                  ),
                  if (checking)
                    const AppLoader(
                      size: AppSpacing.touchTarget,
                      label: 'Memeriksa koneksi WhatsApp',
                    )
                  else
                    AppIconButton(label: 'Uji koneksi', icon: AppIcons.refresh, onPressed: onCheck),
                ],
              )
            else
              AppButton(
                'Hubungkan WhatsApp',
                variant: AppButtonVariant.actionOutline,
                onPressed: onConnect,
              ),
          ],
        ),
      ),
    ],
  );
}
