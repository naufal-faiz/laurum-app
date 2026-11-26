import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laurum/core/icons/app_icons.dart';
import 'package:laurum/features/proposals/state/proposal_history.dart';
import 'package:laurum/features/proposals/widgets/proposal_history_section.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';
import 'package:laurum/shared/widgets/molecules/app_bar_sub.dart';
import 'package:laurum/shared/widgets/molecules/empty_state.dart';
import 'package:laurum/shared/widgets/templates/sub_scaffold.dart';

class ProposalHistoryPage extends ConsumerWidget {
  const ProposalHistoryPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(proposalHistoryProvider);
    final filter = ref.watch(proposalHistoryFilterProvider);
    return SubScaffold(
      title: 'Riwayat usulan AI',
      backLabel: 'Kembali',
      appBarVariant: AppBarSubVariant.detail,
      onBack: () => context.canPop() ? context.pop() : context.go('/lainnya/ai'),
      body: history.when(
        loading: () => const Center(child: AppText('Memuat riwayat...')),
        error: (_, _) => EmptyState(
          title: 'Gagal memuat riwayat',
          icon: AppIcons.alert,
          actionLabel: 'Coba lagi',
          onAction: () => ref.invalidate(proposalHistoryProvider),
        ),
        data: (value) => ProposalHistorySection(
          history: value,
          filter: filter,
          onFilter: ref.read(proposalHistoryFilterProvider.notifier).select,
          onOpen: (p) => context.push('/antrean/usulan/${p.id}'),
        ),
      ),
    );
  }
}
