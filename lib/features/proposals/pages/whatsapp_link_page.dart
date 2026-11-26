import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/features/proposals/state/whatsapp_link.dart';
import 'package:laurum/features/proposals/widgets/whatsapp_link_section.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';
import 'package:laurum/shared/widgets/molecules/app_bar_sub.dart';
import 'package:laurum/shared/widgets/templates/sub_scaffold.dart';

class WhatsappLinkPage extends ConsumerWidget {
  const WhatsappLinkPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(whatsappLinkProvider);
    final actions = ref.read(whatsappLinkProvider.notifier);
    return SubScaffold(
      title: 'Hubungkan WhatsApp',
      backLabel: 'Kembali',
      appBarVariant: AppBarSubVariant.detail,
      onBack: () => context.canPop() ? context.pop() : context.go('/lainnya/ai'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: WhatsappLinkSection(
          state: state,
          onMode: actions.selectMode,
          onPhone: actions.updatePhone,
          onCheck: actions.check,
          onRefresh: actions.refresh,
          onCopy: (code) async {
            await Clipboard.setData(ClipboardData(text: code));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: AppColors.ink,
                  content: AppText('Kode pasangan disalin.', color: AppColors.onPrimary),
                ),
              );
            }
          },
          onDone: () => context.go('/lainnya/ai'),
        ),
      ),
    );
  }
}
