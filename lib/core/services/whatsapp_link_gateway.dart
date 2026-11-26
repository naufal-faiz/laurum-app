enum WaConnectionStatus { belum, menunggu, terhubung, terputus }

class WaConnectResult {
  const WaConnectResult({
    required this.code,
    this.qr,
    this.pairingCode,
    this.expiresInSeconds = 60,
  });

  final String code;
  final String? qr;
  final String? pairingCode;
  final int expiresInSeconds;

  bool get connected => code == 'already_connected';
  bool get waiting => code == 'qr' || code == 'pairing';
}

class WaStatusResult {
  const WaStatusResult({required this.code, required this.status, this.phone});

  final String code;
  final WaConnectionStatus status;
  final String? phone;

  bool get ok => code == 'ok' || code == 'no_connection';
  bool get connected => status == WaConnectionStatus.terhubung;
}

abstract class WhatsappLinkGateway {
  bool get initiallyConnected;
  Future<WaConnectResult> connect({String? number});
  Future<WaStatusResult> status();
  Future<bool> disconnect();
}

/// Dummy build only: no network, no real QR or pairing code.
class FakeWhatsappLinkGateway implements WhatsappLinkGateway {
  FakeWhatsappLinkGateway({
    this.connected = true,
    this.qr,
    this.pairingCode,
    this.phone = '0813-7788-1122',
  });

  bool connected;
  String? qr;
  String? pairingCode;
  String? phone;

  @override
  bool get initiallyConnected => connected;

  @override
  Future<WaConnectResult> connect({String? number}) async {
    if (connected) return const WaConnectResult(code: 'already_connected');
    if (number == null || number.isEmpty) {
      return WaConnectResult(code: 'qr', qr: qr);
    }
    return WaConnectResult(code: 'pairing', qr: qr, pairingCode: pairingCode);
  }

  @override
  Future<WaStatusResult> status() async => WaStatusResult(
    code: connected ? 'ok' : 'no_connection',
    status: connected ? WaConnectionStatus.terhubung : WaConnectionStatus.belum,
    phone: connected ? phone : null,
  );

  @override
  Future<bool> disconnect() async {
    connected = false;
    return true;
  }
}
