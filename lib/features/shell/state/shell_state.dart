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
typedef WhatsappConnectionState = ({bool connected, String? phone});

final whatsappConnectionProvider =
    NotifierProvider.autoDispose<WhatsappConnection, WhatsappConnectionState>(
      WhatsappConnection.new,
    );

class WhatsappConnection extends Notifier<WhatsappConnectionState> {
  @override
  WhatsappConnectionState build() {
    final gateway = ref.watch(whatsappLinkGatewayProvider);
    if (gateway is FakeWhatsappLinkGateway) {
      ref.keepAlive();
      final connected = gateway.initiallyConnected;
      return (connected: connected, phone: connected ? gateway.phone : null);
    } else if (ref.watch(accountIdentityProvider) == null) {
      return (connected: false, phone: null);
    }
    if (gateway.initiallyConnected) return (connected: true, phone: null);
    final request = ref;
    Future.microtask(() async {
      if (request.mounted) await refresh();
    });
    return (connected: false, phone: null);
  }

  Future<bool> refresh() async {
    final request = ref;
    final result = await request.read(whatsappLinkGatewayProvider).status();
    if (!request.mounted) return false;
    if (result.ok) apply(result.status, phone: result.phone);
    return result.ok;
  }

  void apply(WaConnectionStatus status, {String? phone}) {
    final connected = status == WaConnectionStatus.terhubung;
    state = (
      connected: connected,
      phone: connected ? (phone ?? state.phone) : null,
    );
  }

  Future<bool> disconnect() async {
    final request = ref;
    final done = await request.read(whatsappLinkGatewayProvider).disconnect();
    if (!request.mounted) return done;
    if (done) state = (connected: false, phone: null);
    return done;
  }

  /// Test helper: mirrors the value into the dummy gateway.
  void setConnected({required bool connected}) {
    final gateway = ref.read(whatsappLinkGatewayProvider);
    if (gateway is FakeWhatsappLinkGateway) gateway.connected = connected;
    final phone = gateway is FakeWhatsappLinkGateway ? gateway.phone : state.phone;
    state = (connected: connected, phone: connected ? phone : null);
  }
}
