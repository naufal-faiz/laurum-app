import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/proposals/state/whatsapp_link.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/atoms/app_card.dart';
import 'package:laurum/shared/widgets/atoms/app_icon.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';
import 'package:laurum/shared/widgets/atoms/app_text_field.dart';
import 'package:laurum/shared/widgets/molecules/banner_message.dart';
import 'package:laurum/shared/widgets/molecules/notice_ai.dart';
import 'package:laurum/shared/widgets/molecules/segmented_control.dart';

class WhatsappLinkSection extends StatelessWidget {
  const WhatsappLinkSection({
    required this.state,
    required this.onMode,
    required this.onPhone,
    required this.onCheck,
    required this.onRefresh,
    required this.onDone,
    super.key,
  });

  final WhatsappLinkState state;
  final ValueChanged<WhatsappLinkMode> onMode;
  final ValueChanged<String> onPhone;
  final VoidCallback onCheck, onRefresh, onDone;

  @override
  Widget build(BuildContext context) {
    final connected = state.status == WhatsappLinkStatus.connected;
    final phoneMode = state.mode == WhatsappLinkMode.phone;
    final (label, action) = switch (state.status) {
      WhatsappLinkStatus.connected => ('Kembali ke pengaturan', onDone),
      WhatsappLinkStatus.expired => ('Muat ulang kode', onRefresh),
      WhatsappLinkStatus.waiting =>
        phoneMode ? ('Minta kode', onRefresh) : ('Periksa koneksi', onCheck),
    };
    final preview = switch ((connected, phoneMode, state.qr, state.pairingCode)) {
      (true, _, _, _) => const AppIcon(AppIcons.check, size: AppSpacing.appBarHeight),
      (false, false, null, _) => const AppIcon(AppIcons.qrCode, size: AppSpacing.appBarHeight),
      (false, false, final qr, _) => Image.memory(
        base64Decode(qr!.split(',').last),
        height: AppSpacing.appBarHeight * 2,
        fit: BoxFit.contain,
      ),
      (false, true, _, null) => const AppText('Ketuk Minta kode.'),
      (false, true, _, final code) => AppText(code!, variant: AppTextVariant.figure),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.cardGap,
      children: [
        const BannerMessage(
          message: 'Gunakan nomor WhatsApp usaha, bukan nomor pribadi.',
          variant: BannerMessageVariant.warning,
        ),
        SegmentedControl(
          labels: const ['Kode QR', 'Nomor telepon'],
          selectedIndex: phoneMode ? 1 : 0,
          onSelected: (index) => onMode(index == 0 ? WhatsappLinkMode.qr : WhatsappLinkMode.phone),
        ),
        if (phoneMode)
          AppTextField(
            label: 'Nomor WhatsApp',
            hint: '08xxxxxxxxxx',
            value: state.phone,
            keyboardType: TextInputType.phone,
            onChanged: onPhone,
          ),
        if (state.error != null)
          BannerMessage(message: state.error!, variant: BannerMessageVariant.error),
        AppCard(
          child: Column(
            spacing: AppSpacing.cardGap,
            children: [
              Center(child: preview),
              AppText(switch ((connected, phoneMode)) {
                (true, _) => 'WhatsApp usaha terhubung.',
                (false, true) => 'Masukkan kode pasangan di WhatsApp.',
                (false, false) => 'Pratinjau kode QR',
              }),
              AppText(switch (state.status) {
                WhatsappLinkStatus.waiting => 'Menunggu pindai',
                WhatsappLinkStatus.connected => 'Terhubung',
                WhatsappLinkStatus.expired => 'Kode kedaluwarsa',
              }, variant: AppTextVariant.section),
            ],
          ),
        ),
        if (!phoneMode && !connected) const AppText('Pindai kode QR di WhatsApp.'),
        AppButton(label, onPressed: action),
        const NoticeAi(),
      ],
    );
  }
}
