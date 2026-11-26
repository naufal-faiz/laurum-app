import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laurum/core/domain/domain_enums.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/proposals/state/ai_settings.dart';
import 'package:laurum/features/proposals/state/proposal_history.dart';
import 'package:laurum/features/proposals/widgets/ai_connection_section.dart';
import 'package:laurum/features/proposals/widgets/ai_preferences_section.dart';
import 'package:laurum/features/shell/state/shell_state.dart';
import 'package:laurum/shared/widgets/molecules/app_bar_sub.dart';
import 'package:laurum/shared/widgets/molecules/banner_message.dart';
import 'package:laurum/shared/widgets/molecules/menu_row.dart';
import 'package:laurum/shared/widgets/molecules/notice_ai.dart';
import 'package:laurum/shared/widgets/molecules/section_header.dart';
import 'package:laurum/shared/widgets/molecules/sync_indicator.dart';
import 'package:laurum/shared/widgets/organisms/confirm_modal.dart';
import 'package:laurum/shared/widgets/templates/sub_scaffold.dart';

class AiSettingsPage extends ConsumerWidget {
  const AiSettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(aiSettingsProvider);
    final actions = ref.read(aiSettingsProvider.notifier);
    final profile = ref.watch(businessProfileProvider).value;
    final connected = ref.watch(whatsappConnectionProvider);
    final check = ref.watch(aiConnectionCheckProvider);
    final history = ref.watch(proposalHistoryProvider).value;
    return SubScaffold(
      title: 'Pengaturan AI & WhatsApp',
      subtitle: 'Pembacaan pesan & persetujuan order',
      backLabel: 'Kembali',
      appBarVariant: AppBarSubVariant.detail,
      onBack: () => context.canPop() ? context.pop() : context.go('/lainnya'),
      trailing: SyncIndicator(
        state: SyncState.values.byName(ref.watch(shellSyncStatusProvider).name),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          const SectionHeader(title: 'Pengaturan AI'),
          const NoticeAi(),
          AiConnectionSection(
            connected: connected,
            phone: profile?.phone ?? '',
            checking: check.isLoading,
            onConnect: () => context.push('/lainnya/ai/hubungkan'),
            onCheck: ref.read(aiConnectionCheckProvider.notifier).run,
            onDisconnect: () async {
              final confirmed = await ConfirmModal.show(
                context: context,
                title: 'Putuskan koneksi WhatsApp?',
                message: 'Pembacaan pesan dijeda. Order dan usulan yang sudah ada tetap tersimpan.',
                confirmLabel: 'Putuskan koneksi',
                destructive: true,
                icon: AppIcons.close,
              );
              if (confirmed == true && context.mounted) {
                await ref.read(whatsappConnectionProvider.notifier).disconnect();
              }
            },
          ),
          if (check.hasError || check.value == false)
            const BannerMessage(
              message: 'Koneksi WhatsApp belum bisa diperiksa. Coba lagi.',
              variant: BannerMessageVariant.warning,
            ),
          AiPreferencesSection(
            value: preferences,
            onRead: (value) => actions.readMessages(enabled: value),
            onGroups: (value) => actions.ignoreGroups(enabled: value),
            onCancellation: (value) => actions.detectCancellation(enabled: value),
          ),
          const SectionHeader(title: 'Riwayat'),
          MenuRow(
            label: 'Riwayat usulan AI',
            subtitle: history == null
                ? null
                : '${history.count(ProposalStatus.disetujui)} disetujui · ${history.count(ProposalStatus.ditolak)} ditolak · ${history.count(ProposalStatus.ditutupOtomatis)} ditutup otomatis',
            icon: AppIcons.time,
            onTap: () => context.push('/lainnya/ai/riwayat'),
          ),
        ],
      ),
    );
  }
}
