import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laurum/features/auth/state/account_identity.dart';
import 'package:laurum/features/shell/state/shell_state.dart';

typedef AiPreferences = ({bool readMessages, bool ignoreGroups, bool detectCancellation});

class AiSettings extends Notifier<AiPreferences> {
  @override
  AiPreferences build() => (readMessages: true, ignoreGroups: true, detectCancellation: true);
  void readMessages({required bool enabled}) => state = (
    readMessages: enabled,
    ignoreGroups: state.ignoreGroups,
    detectCancellation: state.detectCancellation,
  );
  void ignoreGroups({required bool enabled}) => state = (
    readMessages: state.readMessages,
    ignoreGroups: enabled,
    detectCancellation: state.detectCancellation,
  );
  void detectCancellation({required bool enabled}) => state = (
    readMessages: state.readMessages,
    ignoreGroups: state.ignoreGroups,
    detectCancellation: enabled,
  );
}

final aiSettingsProvider = NotifierProvider<AiSettings, AiPreferences>(AiSettings.new);

final aiConnectionCheckProvider = NotifierProvider.autoDispose<AiConnectionCheck, AsyncValue<bool>>(
  AiConnectionCheck.new,
);

class AiConnectionCheck extends Notifier<AsyncValue<bool>> {
  @override
  AsyncValue<bool> build() {
    ref.watch(accountIdentityProvider);
    return const AsyncData(true);
  }

  Future<void> run() async {
    if (state.isLoading) return;
    final request = ref;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      request.read(whatsappConnectionProvider.notifier).refresh,
    );
    if (request.mounted) state = result;
  }
}
