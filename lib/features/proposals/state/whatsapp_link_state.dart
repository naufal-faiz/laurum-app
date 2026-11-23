enum WhatsappLinkStatus { waiting, connected, expired }

enum WhatsappLinkMode { qr, phone }

typedef WhatsappLinkState = ({
  WhatsappLinkStatus status,
  WhatsappLinkMode mode,
  String phone,
  String? qr,
  String? pairingCode,
  String? error,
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
}) => (
  status: status ?? base.status,
  mode: mode ?? base.mode,
  phone: phone ?? base.phone,
  qr: identical(qr, _unchanged) ? base.qr : qr as String?,
  pairingCode: identical(pairingCode, _unchanged) ? base.pairingCode : pairingCode as String?,
  error: error,
);

WhatsappLinkState idleWhatsappLink(WhatsappLinkStatus status) => (
  status: status,
  mode: WhatsappLinkMode.qr,
  phone: '',
  qr: null,
  pairingCode: null,
  error: null,
);

String whatsappLinkDigits(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

WhatsappLinkState whatsappLinkError(WhatsappLinkState base, String message) =>
    copyWhatsappLink(base, qr: null, pairingCode: null, error: message);
