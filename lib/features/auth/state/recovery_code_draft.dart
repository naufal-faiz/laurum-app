import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Transient draft that only draws the OTP boxes. The code never enters the
/// reset view state and is disposed with the page.
final recoveryCodeDraftProvider = NotifierProvider.autoDispose<RecoveryCodeDraft, String>(
  RecoveryCodeDraft.new,
);

class RecoveryCodeDraft extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;

  void clear() => state = '';
}
