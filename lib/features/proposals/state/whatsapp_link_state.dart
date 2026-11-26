import 'package:laurum/core/services/whatsapp_link_gateway.dart';

enum WhatsappLinkStatus { waiting, connected, expired }

enum WhatsappLinkMode { qr, phone }

enum WhatsappLinkActivity { idle, loadingCode, checking }

typedef WhatsappLinkState = ({
  WhatsappLinkStatus status,
  WhatsappLinkMode mode,
  String phone,
  String? qr,
  String? pairingCode,
  String? error,
  WhatsappLinkActivity activity,
});

const _unchanged = Object();

WhatsappLinkState copyWhatsappLink(
  WhatsappLinkState base, {
  WhatsappLinkStatus? status,
  WhatsappLinkMode? mode,
  String? phone,
  Object? qr = _unchanged,
  Object? pairingCode = _unchanged,
  String? error,
  WhatsappLinkActivity? activity,
}) => (
  status: status ?? base.status,
  mode: mode ?? base.mode,
  phone: phone ?? base.phone,
  qr: identical(qr, _unchanged) ? base.qr : qr as String?,
  pairingCode: identical(pairingCode, _unchanged) ? base.pairingCode : pairingCode as String?,
  error: error,
  activity: activity ?? base.activity,
);

WhatsappLinkState idleWhatsappLink(WhatsappLinkStatus status) => (
  status: status,
  mode: WhatsappLinkMode.qr,
  phone: '',
  qr: null,
  pairingCode: null,
  error: null,
  activity: WhatsappLinkActivity.idle,
);

String whatsappLinkDigits(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

WhatsappLinkState whatsappLinkError(WhatsappLinkState base, String message) =>
    copyWhatsappLink(base, qr: null, pairingCode: null, error: message);

WhatsappLinkState resetWhatsappLinkCode(
  WhatsappLinkState base, {
  WhatsappLinkMode? mode,
  String? phone,
}) => copyWhatsappLink(
  base,
  mode: mode,
  phone: phone,
  status: WhatsappLinkStatus.waiting,
  qr: null,
  pairingCode: null,
);

WhatsappLinkState whatsappLinkCodeResult(WhatsappLinkState base, WaConnectResult result) {
  final idle = copyWhatsappLink(base, activity: WhatsappLinkActivity.idle);
  if (result.waiting) {
    return copyWhatsappLink(
      idle,
      status: WhatsappLinkStatus.waiting,
      qr: result.qr,
      pairingCode: result.pairingCode,
    );
  }
  return whatsappLinkError(
    idle,
    result.code == 'invalid_number'
        ? 'Nomor tidak valid. Gunakan format 08...'
        : 'Koneksi belum tersedia. Coba lagi.',
  );
}
