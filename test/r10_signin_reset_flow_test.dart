import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:laurum/core/services/auth_service.dart';
import 'package:laurum/core/services/service_providers.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';

import 'antrean_test_host.dart';
import 'r10_test_host.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  testWidgets('incorrect credentials show safe error; correct email login opens queue', (
    tester,
  ) async {
    final scope = r10Scope();
    final host = await pumpAntrean(tester, container: scope, location: '/masuk');
    await fillAuthField(tester, 'Email', 'ratna@example.com');
    await fillAuthField(tester, 'Password', 'wrong');
    await tapAuthButton(tester, 'Masuk');
    expect(find.text('Email atau password tidak cocok.'), findsOneWidget);
    expect(host.router.routeInformationProvider.value.uri.path, '/masuk');
    await fillAuthField(tester, 'Password', 'Laundry123!');
    await tapAuthButton(tester, 'Masuk');
    expect(find.text('Antrean aktif'), findsOneWidget);
    expect(scope.read(authServiceProvider).usesPassword, isTrue);
  });
  testWidgets('valid reset code opens password form and saves the new password', (tester) async {
    final scope = r10Scope();
    final host = await pumpAntrean(tester, container: scope, location: '/lupa-password');
    await fillAuthField(tester, 'Email', 'ratna@example.com');
    await tapAuthButton(tester, 'Kirim kode');
    await tester.enterText(authField('Kode verifikasi'), '111111');
    await tester.pumpAndSettle();
    expect(find.text('1'), findsWidgets);
    await tapAuthButton(tester, 'Verifikasi');
    expect(
      find.text('Kode tidak dapat diverifikasi. Periksa kode atau kirim ulang.'),
      findsOneWidget,
    );
    await tester.enterText(authField('Kode verifikasi'), '12345678');
    await tester.pumpAndSettle();
    expect(find.text('8'), findsOneWidget);
    await tapAuthButton(tester, 'Verifikasi');
    expect(host.router.routeInformationProvider.value.uri.path, '/password-baru');
    await fillAuthField(tester, 'Password', 'Laundry123!');
    await fillAuthField(tester, 'Konfirmasi password', 'Laundry123!');
    await tapAuthButton(tester, 'Simpan password');
    expect(find.text('Password baru harus berbeda dari password saat ini.'), findsOneWidget);
    expect(host.router.routeInformationProvider.value.uri.path, '/password-baru');
    await fillAuthField(tester, 'Password', 'Laundry2026!');
    await fillAuthField(tester, 'Konfirmasi password', 'Laundry2026!');
    await tapAuthButton(tester, 'Simpan password');
    expect(host.router.routeInformationProvider.value.uri.path, '/masuk');
    expect(scope.read(authServiceProvider).isSignedIn, isFalse);
    await fillAuthField(tester, 'Email', 'ratna@example.com');
    await fillAuthField(tester, 'Password', 'Laundry123!');
    await tapAuthButton(tester, 'Masuk');
    expect(host.router.routeInformationProvider.value.uri.path, '/masuk');
    await fillAuthField(tester, 'Password', 'Laundry2026!');
    await tapAuthButton(tester, 'Masuk');
    expect(find.text('Antrean aktif'), findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
  });
  testWidgets('reset notice identical; cooldown persists across leaving page and expires', (
    tester,
  ) async {
    final scope = r10Scope();
    final host = await pumpAntrean(tester, container: scope, location: '/lupa-password');
    await fillAuthField(tester, 'Email', 'ratna@example.com');
    await tapAuthButton(tester, 'Kirim kode');
    expect(find.text('Kode dikirim ke'), findsOneWidget);
    expect(
      tester.widget<AppButton>(find.widgetWithText(AppButton, 'Kirim ulang kode')).onPressed,
      isNull,
    );
    host.router.go('/masuk');
    await tester.pumpAndSettle();
    host.router.go('/lupa-password');
    await tester.pumpAndSettle();
    expect(find.textContaining('Kirim ulang kode dalam'), findsOneWidget);
    await tester.enterText(authField('Kode verifikasi'), '12345678');
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
    await tapAuthButton(tester, 'Kirim ulang kode');
    expect(find.text('8'), findsNothing);
    await tapAuthButton(tester, 'Verifikasi');
    expect(find.text('Masukkan kode verifikasi dari email.'), findsOneWidget);
    await tapAuthText(tester, 'Ganti email');
    await fillAuthField(tester, 'Email', 'unknown@example.com');
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
    await tapAuthButton(tester, 'Kirim kode');
    expect(find.text('Kode dikirim ke'), findsOneWidget);
    final auth = scope.read(authServiceProvider) as FakeAuthService;
    expect(auth.authActionLogs.where((a) => a == 'sendPasswordReset'), hasLength(3));
    expect(auth.authActionLogs.join(), isNot(contains('@')));
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
  });
}
