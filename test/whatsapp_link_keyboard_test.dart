import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:laurum/shared/widgets/atoms/app_button.dart';
import 'package:laurum/shared/widgets/atoms/app_text_field.dart';

import 'antrean_test_host.dart';
import 'keyboard_test_helper.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  testWidgets('WhatsApp phone pairing keeps the field and action above 300dp', (tester) async {
    configureKeyboardTest(tester);
    await pumpAntrean(tester, location: '/lainnya/ai/hubungkan');
    await tester.tap(find.text('Nomor telepon'));
    await tester.pumpAndSettle();
    final phone = find.byWidgetPredicate(
      (widget) => widget is AppTextField && widget.label == 'Nomor WhatsApp',
    );
    await expectKeyboardVisible(
      tester,
      field: find.descendant(of: phone, matching: find.byType(TextField)),
      save: find.widgetWithText(AppButton, 'Minta kode'),
    );
  });
}
