import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:laurum/features/auth/widgets/auth_submit_section.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';

import 'antrean_test_host.dart';
import 'keyboard_test_helper.dart';
import 'r10_test_host.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  testWidgets('reset code and verify remain above the keyboard', (tester) async {
    configureKeyboardTest(tester, size: const Size(320, 844));
    await pumpAntrean(tester, container: r10Scope(), location: '/lupa-password');
    await fillAuthField(tester, 'Email', 'ratna@example.com');
    await tapAuthButton(tester, 'Kirim kode');
    await expectKeyboardVisible(
      tester,
      field: authField('Kode verifikasi'),
      save: find.widgetWithText(AppButton, 'Verifikasi'),
    );
    await tester.pump(const Duration(seconds: 61));
  });
  for (final entry in {
    '/masuk': ['Email', 'Password'],
    '/daftar': ['Nama', 'Email', 'Password', 'Konfirmasi password'],
    '/lupa-password': ['Email'],
  }.entries) {
    for (final label in entry.value) {
      testWidgets('${entry.key} $label and save above keyboard 300dp', (
        tester,
      ) async {
        configureKeyboardTest(tester, size: const Size(320, 844));
        await pumpAntrean(tester, container: r10Scope(), location: entry.key);
        final save = switch (entry.key) {
          '/masuk' => 'Masuk',
          '/daftar' => 'Daftar',
          _ => 'Kirim kode',
        };
        await expectKeyboardVisible(
          tester,
          field: authField(label),
          save: entry.key == '/masuk' || entry.key == '/daftar'
              ? find.descendant(
                  of: find.byType(AuthSubmitSection),
                  matching: find.text(save),
                )
              : find.widgetWithText(AppButton, save),
        );
      });
    }
  }
  testWidgets('/password-baru Password and save above keyboard 300dp', (
    tester,
  ) async {
    configureKeyboardTest(tester, size: const Size(320, 844));
    await pumpAntrean(
      tester,
      container: r10RecoveryScope(),
      location: '/password-baru',
    );
    await expectKeyboardVisible(
      tester,
      field: authField('Password'),
      save: find.widgetWithText(AppButton, 'Simpan password'),
    );
  });
}
