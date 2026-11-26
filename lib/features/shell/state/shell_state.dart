import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laurum/core/services/repository_providers.dart';
import 'package:laurum/core/services/service_providers.dart';
import 'package:laurum/core/services/sync_service.dart';
import 'package:laurum/core/services/whatsapp_link_gateway.dart';
import 'package:laurum/features/auth/state/account_identity.dart';

final businessClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final businessProfileProvider = FutureProvider(
  (ref) => ref.watch(businessRepositoryProvider).getProfile(),
);
final shellSyncProvider = StreamProvider<SyncServiceStatus>((ref) async* {
  final service = ref.watch(syncServiceProvider);
  yield service.currentStatus;
  yield* service.statusStream;
});
final shellSyncStatusProvider = Provider<SyncServiceStatus>((ref) {
  final async = ref.watch(shellSyncProvider);
  return async.hasError ? SyncServiceStatus.gagal : async.value ?? SyncServiceStatus.menyimpan;
});
final whatsappConnectionProvider = NotifierProvider.autoDispose<WhatsappConnection, bool>(
  WhatsappConnection.new,
);

class WhatsappConnection extends Notifier<bool> {
  @override
  bool build() {
    final gateway = ref.watch(whatsappLinkGatewayProvider);
    if (gateway is FakeWhatsappLinkGateway) {
      ref.keepAlive();
    } else if (ref.watch(accountIdentityProvider) == null) {
      return false;
    }
    if (gateway.initiallyConnected) return true;
    final request = ref;
    Future.microtask(() async {
      if (request.mounted) await refresh();
    });
    return false;
  }

  Future<bool> refresh() async {
    final request = ref;
    final result = await request.read(whatsappLinkGatewayProvider).status();
    if (!request.mounted) return false;
    if (result.ok) apply(result.status);
    return result.ok;
  }

  void apply(WaConnectionStatus status) => state = status == WaConnectionStatus.terhubung;

  Future<bool> disconnect() async {
    final request = ref;
    final done = await request.read(whatsappLinkGatewayProvider).disconnect();
    if (!request.mounted) return done;
    if (done) state = false;
    return done;
  }

  /// Test helper: mirrors the value into the dummy gateway.
  void setConnected({required bool connected}) {
    state = connected;
    final gateway = ref.read(whatsappLinkGatewayProvider);
    if (gateway is FakeWhatsappLinkGateway) gateway.connected = connected;
  }
}
