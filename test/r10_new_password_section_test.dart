import 'package:flutter_test/flutter_test.dart';
import 'package:laurum/features/auth/state/auth_form_view.dart';
import 'package:laurum/features/auth/widgets/new_password_section.dart';

import 'r10_test_host.dart';

void main() {
  testWidgets(
    'new password section delegates fields and shows success or error',
    (tester) async {
      final calls = <String>[];
      await pumpAuthSection(
        tester,
        NewPasswordSection(
          data: const AuthFormView(),
          onPassword: (value) => calls.add('password:$value'),
          onConfirmation: (value) => calls.add('confirmation:$value'),
          onToggle: () => calls.add('toggle'),
          onSubmit: () => calls.add('submit'),
          onContinue: () => calls.add('continue'),
          onSignIn: () => calls.add('signin'),
        ),
      );
      expect(find.text('PASSWORD YANG KUAT'), findsOneWidget);
      expect(find.text('Kombinasi huruf besar, kecil & angka'), findsOneWidget);
      await tester.enterText(authField('Password'), 'NewPass123!');
      await tester.enterText(authField('Konfirmasi password'), 'NewPass123!');
      await tester.tap(find.byTooltip('Tampilkan password').first);
      expect(calls, [
        'password:NewPass123!',
        'confirmation:NewPass123!',
        'toggle',
      ]);

      await pumpAuthSection(
        tester,
        NewPasswordSection(
          data: const AuthFormView(done: true),
          onPassword: (_) {},
          onConfirmation: (_) {},
          onToggle: () {},
          onSubmit: () {},
          onContinue: () {},
          onSignIn: () {},
        ),
      );
      expect(find.text('Password berhasil diperbarui'), findsOneWidget);
      expect(find.text('Simpan password'), findsNothing);
      expect(find.text('Lanjut'), findsOneWidget);

      await pumpAuthSection(
        tester,
        NewPasswordSection(
          data: const AuthFormView(
            error: 'Password baru tidak dapat disimpan.',
          ),
          onPassword: (_) {},
          onConfirmation: (_) {},
          onToggle: () {},
          onSubmit: () {},
          onContinue: () {},
          onSignIn: () {},
        ),
      );
      expect(find.text('Password baru tidak dapat disimpan.'), findsOneWidget);
    },
  );
}
