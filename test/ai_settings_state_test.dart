import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laurum/core/services/service_providers.dart';
import 'package:laurum/core/services/whatsapp_link_gateway.dart';
import 'package:laurum/features/auth/state/account_identity.dart';
import 'package:laurum/features/proposals/state/ai_settings.dart';
import 'package:laurum/features/proposals/state/whatsapp_link.dart';
import 'package:laurum/features/shell/state/shell_state.dart';

void main() {
  test('switching accounts discards the former WhatsApp status and delayed responses', () async {
    final gateway = _DeferredStatusGateway();
    final scope = ProviderContainer(
      overrides: [
        accountIdentityProvider.overrideWith(_TestAccountIdentity.new),
        whatsappLinkGatewayProvider.overrideWithValue(gateway),
      ],
    );
    addTearDown(scope.dispose);
    final status = scope.listen(whatsappConnectionProvider, (_, _) {});
    addTearDown(status.close);
    await pumpEventQueue();
    gateway.requests.single.complete(
      const WaStatusResult(
        code: 'ok',
        status: WaConnectionStatus.terhubung,
        phone: '0813-7788-1122',
      ),
    );
    await pumpEventQueue();
    expect(status.read().connected, isTrue);
    expect(status.read().phone, '0813-7788-1122');

    final previousRefresh = scope.read(whatsappConnectionProvider.notifier).refresh();
    (scope.read(accountIdentityProvider.notifier) as _TestAccountIdentity).switchTo('owner-b');
    await pumpEventQueue();
    expect(status.read().connected, isFalse);
    gateway.requests.last.complete(
      const WaStatusResult(code: 'no_connection', status: WaConnectionStatus.belum),
    );
    gateway.requests[1].complete(
      const WaStatusResult(code: 'ok', status: WaConnectionStatus.terhubung),
    );
    await previousRefresh;
    expect(status.read().connected, isFalse);
  });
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
    final check = scope.read(whatsappLinkProvider.notifier).check();
    expect(scope.read(whatsappLinkProvider).activity, WhatsappLinkActivity.checking);
    await check;
    await tester.pump();
    expect(scope.read(whatsappConnectionProvider).connected, isTrue);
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

class _TestAccountIdentity extends AccountIdentity {
  @override
  String? build() => 'owner-a';

  void switchTo(String id) => state = id;
}

class _DeferredStatusGateway implements WhatsappLinkGateway {
  final requests = <Completer<WaStatusResult>>[];

  @override
  bool get initiallyConnected => false;

  @override
  Future<WaStatusResult> status() {
    final result = Completer<WaStatusResult>();
    requests.add(result);
    return result.future;
  }

  @override
  Future<WaConnectResult> connect({String? number}) => throw UnimplementedError();

  @override
  Future<bool> disconnect() => throw UnimplementedError();
}
