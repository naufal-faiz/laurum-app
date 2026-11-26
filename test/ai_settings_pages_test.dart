import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:laurum/core/services/service_providers.dart';
import 'package:laurum/core/services/whatsapp_link_gateway.dart';
import 'package:laurum/features/proposals/state/ai_settings.dart';
import 'package:laurum/features/proposals/state/whatsapp_link.dart';
import 'package:laurum/features/shell/state/shell_state.dart';
import 'package:laurum/main_dummy.dart';
import 'package:laurum/shared/widgets/atoms/app_loader.dart';
import 'package:laurum/shared/widgets/atoms/app_switch.dart';
import 'package:laurum/shared/widgets/molecules/toggle_row.dart';
import 'package:laurum/shared/widgets/organisms/bottom_nav_bar.dart';

import 'antrean_test_host.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  testWidgets('settings toggle, confirmed disconnect and reconnect update shell', (tester) async {
    final host = await pumpAntrean(tester, location: '/lainnya/ai');
    final toggle = find.widgetWithText(ToggleRow, 'Baca pesan WhatsApp');
    await tester.scrollUntilVisible(toggle, 180, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: toggle, matching: find.byType(AppSwitch)));
    await tester.pumpAndSettle();
    expect(host.container.read(aiSettingsProvider).readMessages, isFalse);
    tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Putuskan koneksi'));
    await tester.pumpAndSettle();
    expect(find.text('Putuskan koneksi WhatsApp?'), findsOneWidget);
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(host.container.read(whatsappConnectionProvider).connected, isTrue);
    await tester.tap(find.text('Putuskan koneksi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Putuskan koneksi').last);
    await tester.pumpAndSettle();
    expect(host.container.read(whatsappConnectionProvider).connected, isFalse);
    await tester.tap(find.text('Hubungkan WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.text('Memuat QR…'), findsOneWidget);
    expect(find.byType(AppLoader), findsOneWidget);
    expect(host.container.read(whatsappLinkProvider).status, WhatsappLinkStatus.waiting);
    (host.container.read(whatsappLinkGatewayProvider) as FakeWhatsappLinkGateway).connected = true;
    await tester.tap(find.text('Periksa koneksi'));
    await tester.pumpAndSettle();
    expect(host.container.read(whatsappLinkProvider).status, WhatsappLinkStatus.connected);
    await tester.tap(find.text('Kembali ke pengaturan'));
    await tester.pumpAndSettle();
    expect(host.container.read(whatsappConnectionProvider).connected, isTrue);
  });
  testWidgets('settings 320px 2x text has no overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpAntrean(tester, location: '/lainnya/ai', textScale: 2);
    expect(tester.takeException(), isNull);
  });
  testWidgets('connection check shows Laurum loader in place and back opens Lainnya', (
    tester,
  ) async {
    final gateway = _PendingCheckGateway();
    final container = ProviderContainer(
      overrides: [
        ...dummyRepositoryOverrides,
        whatsappLinkGatewayProvider.overrideWithValue(gateway),
      ],
    );
    final host = await pumpAntrean(tester, location: '/lainnya/ai', container: container);
    expect(find.byType(BottomNavBar), findsNothing);
    final check = find.byTooltip('Uji koneksi');
    expect(
      tester.getCenter(check).dy,
      closeTo(tester.getCenter(find.text('Putuskan koneksi')).dy, 1),
    );
    await tester.tap(check);
    await tester.pump();
    expect(find.byType(AppLoader), findsOneWidget);
    expect(check, findsNothing);
    gateway.result.complete(const WaStatusResult(code: 'ok', status: WaConnectionStatus.terputus));
    await tester.pumpAndSettle();
    expect(find.byType(AppLoader), findsNothing);
    expect(find.text('Hubungkan WhatsApp'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(host.router.routeInformationProvider.value.uri.path, '/lainnya');
  });
}

class _PendingCheckGateway extends FakeWhatsappLinkGateway {
  final result = Completer<WaStatusResult>();

  @override
  Future<WaStatusResult> status() => result.future;
}
