import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laurum/core/services/repository_providers.dart';
import 'package:laurum/core/services/service_providers.dart';
import 'package:laurum/core/services/sync_service.dart';
import 'package:laurum/core/services/whatsapp_link_gateway.dart';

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
final whatsappConnectionProvider = NotifierProvider<WhatsappConnection, bool>(
  WhatsappConnection.new,
);

class WhatsappConnection extends Notifier<bool> {
  @override
  bool build() {
    final gateway = ref.watch(whatsappLinkGatewayProvider);
    if (gateway.initiallyConnected) return true;
    Future.microtask(refresh);
    return false;
  }

  Future<void> refresh() async {
    final result = await ref.read(whatsappLinkGatewayProvider).status();
    if (!ref.mounted) return;
    if (result.ok) apply(result.status);
  }

  void apply(WaConnectionStatus status) => state = status == WaConnectionStatus.terhubung;

  Future<bool> disconnect() async {
    final done = await ref.read(whatsappLinkGatewayProvider).disconnect();
    if (!ref.mounted) return done;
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
