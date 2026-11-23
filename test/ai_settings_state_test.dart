import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laurum/core/services/service_providers.dart';
import 'package:laurum/core/services/whatsapp_link_gateway.dart';
import 'package:laurum/features/proposals/state/ai_settings.dart';
import 'package:laurum/features/proposals/state/whatsapp_link.dart';
import 'package:laurum/features/shell/state/shell_state.dart';

void main() {
  test('AI preferences toggle independently and persist in provider scope', () {
    final scope = ProviderContainer();
    addTearDown(scope.dispose);
    final actions = scope.read(aiSettingsProvider.notifier);
    actions.readMessages(enabled: false);
    expect(scope.read(aiSettingsProvider).readMessages, isFalse);
    expect(scope.read(aiSettingsProvider).ignoreGroups, isTrue);
    actions.ignoreGroups(enabled: false);
    actions.detectCancellation(enabled: false);
    expect(scope.read(aiSettingsProvider).detectCancellation, isFalse);
    expect(scope.read(aiSettingsProvider).ignoreGroups, isFalse);
    actions.readMessages(enabled: true);
    expect(scope.read(aiSettingsProvider).readMessages, isTrue);
  });
  testWidgets('QR expires, refreshes and connects when the status opens', (tester) async {
    final gateway = FakeWhatsappLinkGateway(connected: false);
    final scope = ProviderContainer(
      overrides: [whatsappLinkGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(scope.dispose);
    final keepAlive = scope.listen(whatsappLinkProvider, (_, _) {});
    addTearDown(keepAlive.close);
    await tester.pump();
    expect(scope.read(whatsappLinkProvider).status, WhatsappLinkStatus.waiting);
    await tester.pump(const Duration(minutes: 1));
    expect(scope.read(whatsappLinkProvider).status, WhatsappLinkStatus.expired);
    await scope.read(whatsappLinkProvider.notifier).refresh();
    await tester.pump();
    expect(scope.read(whatsappLinkProvider).status, WhatsappLinkStatus.waiting);
    gateway.connected = true;
    await scope.read(whatsappLinkProvider.notifier).check();
    await tester.pump();
    expect(scope.read(whatsappConnectionProvider), isTrue);
    expect(scope.read(whatsappLinkProvider).status, WhatsappLinkStatus.connected);
    await tester.pump(const Duration(minutes: 1));
    expect(scope.read(whatsappLinkProvider).status, WhatsappLinkStatus.connected);
  });
  testWidgets('Phone mode requires a number before asking for a pairing code', (tester) async {
    final gateway = FakeWhatsappLinkGateway(connected: false, pairingCode: 'ABCD1234');
    final scope = ProviderContainer(
      overrides: [whatsappLinkGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(scope.dispose);
    final keepAlive = scope.listen(whatsappLinkProvider, (_, _) {});
    addTearDown(keepAlive.close);
    final actions = scope.read(whatsappLinkProvider.notifier);
    actions.selectMode(WhatsappLinkMode.phone);
    await actions.refresh();
    await tester.pump();
    expect(scope.read(whatsappLinkProvider).error, 'Nomor WhatsApp wajib diisi.');
    expect(scope.read(whatsappLinkProvider).pairingCode, isNull);
    actions.updatePhone('0812-3456-7890');
    await actions.refresh();
    await tester.pump();
    expect(scope.read(whatsappLinkProvider).error, isNull);
    expect(scope.read(whatsappLinkProvider).pairingCode, 'ABCD1234');
    // Let the pairing window lapse so no timer outlives the test.
    await tester.pump(const Duration(minutes: 2));
    expect(scope.read(whatsappLinkProvider).status, WhatsappLinkStatus.expired);
  });
}
