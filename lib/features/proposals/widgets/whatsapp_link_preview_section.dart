import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_dimensions.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/proposals/state/whatsapp_link_state.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/atoms/app_card.dart';
import 'package:laurum/shared/widgets/atoms/app_icon.dart';
import 'package:laurum/shared/widgets/atoms/app_loader.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';

class WhatsappLinkPreviewSection extends StatelessWidget {
  const WhatsappLinkPreviewSection({required this.state, this.onCopy, super.key});

  final WhatsappLinkState state;
  final ValueChanged<String>? onCopy;

  @override
  Widget build(BuildContext context) {
    final phoneMode = state.mode == WhatsappLinkMode.phone;
    final expired = state.status == WhatsappLinkStatus.expired;
    final connected = state.status == WhatsappLinkStatus.connected;
    final checking = state.activity == WhatsappLinkActivity.checking;
    final loadingCode = state.activity == WhatsappLinkActivity.loadingCode;
    final code = state.pairingCode?.replaceAll(RegExp(r'[\s-]'), '');
    final qr = state.qr;
    final loading = loadingCode || (!phoneMode && qr == null && state.error == null && !expired);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.cardGap,
        children: [
          if (connected)
            const AppIcon(AppIcons.check, size: AppDimensions.iconLarge, color: AppColors.success)
          else if (loading || checking)
            TickerMode(
              enabled: loadingCode || checking,
              child: AppLoader(
                label: checking
                    ? 'Menghubungkan'
                    : phoneMode
                    ? 'Memuat kode'
                    : 'Memuat QR',
              ),
            )
          else if (!expired && !phoneMode && qr != null)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSpacing.appBarHeight * 4),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.memory(
                    base64Decode(qr.split(',').last),
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.none,
                    semanticLabel: 'Kode QR WhatsApp',
                  ),
                ),
              ),
            )
          else if (!expired && code != null && code.isNotEmpty) ...[
            const AppText(
              'Kode pasangan',
              variant: AppTextVariant.label,
              textAlign: TextAlign.center,
            ),
            AppText(
              code.length == 8 ? '${code.substring(0, 4)} - ${code.substring(4)}' : code,
              variant: AppTextVariant.figure,
              textAlign: TextAlign.center,
            ),
            AppButton(
              'Salin kode',
              icon: AppIcons.copy,
              variant: AppButtonVariant.actionOutline,
              onPressed: onCopy == null ? null : () => onCopy!(code),
            ),
          ],
          AppText(
            switch ((connected, checking, loading, expired, phoneMode)) {
              (true, _, _, _, _) => 'Terhubung',
              (_, true, _, _, _) => 'Menghubungkan…',
              (_, _, true, _, false) => 'Memuat QR…',
              (_, _, true, _, true) => 'Memuat kode…',
              (_, _, _, true, _) => 'Kode kedaluwarsa',
              (_, _, _, _, true) =>
                code == null ? 'Ketuk Minta kode.' : 'Masukkan kode pasangan di WhatsApp.',
              _ => state.error == null ? 'Menunggu pindai' : 'Kode QR belum tersedia',
            },
            variant: AppTextVariant.label,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
