import 'package:flutter/material.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/proposals/state/whatsapp_link_state.dart';
import 'package:laurum/features/proposals/widgets/whatsapp_link_preview_section.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/atoms/app_card.dart';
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
    this.onCopy,
    super.key,
  });

  final WhatsappLinkState state;
  final ValueChanged<WhatsappLinkMode> onMode;
  final ValueChanged<String> onPhone;
  final VoidCallback onCheck, onRefresh, onDone;
  final ValueChanged<String>? onCopy;

  @override
  Widget build(BuildContext context) {
    final connected = state.status == WhatsappLinkStatus.connected;
    final phoneMode = state.mode == WhatsappLinkMode.phone;
    final busy = state.activity != WhatsappLinkActivity.idle;
    final (label, action) = switch ((state.activity, state.status)) {
      (WhatsappLinkActivity.checking, _) => ('Menghubungkan…', null),
      (WhatsappLinkActivity.loadingCode, _) => (phoneMode ? 'Memuat kode…' : 'Memuat QR…', null),
      (_, WhatsappLinkStatus.connected) => ('Kembali ke pengaturan', onDone),
      (_, WhatsappLinkStatus.expired) => ('Muat ulang kode', onRefresh),
      (_, WhatsappLinkStatus.waiting) when phoneMode && state.pairingCode == null => (
        'Minta kode',
        onRefresh,
      ),
      _ => ('Periksa koneksi', onCheck),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.cardGap,
      children: [
        if (!connected) ...[
          const BannerMessage(
            message: 'Gunakan nomor WhatsApp usaha, bukan nomor pribadi.',
            variant: BannerMessageVariant.warning,
          ),
          SegmentedControl(
            labels: const ['Kode QR', 'Nomor telepon'],
            selectedIndex: phoneMode ? 1 : 0,
            onSelected: busy ? null : (i) => onMode(WhatsappLinkMode.values[i]),
          ),
        ],
        if (phoneMode && !connected)
          AppTextField(
            label: 'Nomor WhatsApp',
            hint: 'Contoh: 0812 3456 7890',
            value: state.phone,
            leadingIcon: AppIcons.phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            enabled: !busy,
            onChanged: onPhone,
          ),
        if (state.error != null)
          BannerMessage(message: state.error!, variant: BannerMessageVariant.error),
        WhatsappLinkPreviewSection(state: state, onCopy: onCopy),
        if (state.qr != null &&
            !phoneMode &&
            !connected &&
            state.status != WhatsappLinkStatus.expired)
          const AppText(
            'Di WhatsApp, buka Perangkat tertaut, lalu pilih Tautkan perangkat dan pindai kode ini.',
            variant: AppTextVariant.label,
          ),
        AppButton(label, busy: busy, onPressed: action),
        const AppCard(
          child: AppText(NoticeAi.message, variant: AppTextVariant.label, color: AppColors.success),
        ),
      ],
    );
  }
}
