import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laurum/core/services/service_providers.dart';
import 'package:laurum/core/services/whatsapp_link_gateway.dart';
import 'package:laurum/features/auth/state/account_identity.dart';
import 'package:laurum/features/proposals/state/whatsapp_link_state.dart';
import 'package:laurum/features/shell/state/shell_state.dart';

export 'package:laurum/features/proposals/state/whatsapp_link_state.dart';

class WhatsappLink extends Notifier<WhatsappLinkState> {
  Timer? _expiry;
  Timer? _poll;

  @override
  WhatsappLinkState build() {
    ref.watch(accountIdentityProvider);
    ref.onDispose(_cancel);
    final connected = ref.read(whatsappConnectionProvider);
    if (!connected) {
      final request = ref;
      Future.microtask(() async {
        if (request.mounted) await refresh();
      });
    }
    return idleWhatsappLink(connected ? WhatsappLinkStatus.connected : WhatsappLinkStatus.waiting);
  }

  void selectMode(WhatsappLinkMode mode) {
    if (state.mode == mode) return;
    _cancel();
    state = copyWhatsappLink(
      state,
      mode: mode,
      status: WhatsappLinkStatus.waiting,
      qr: null,
      pairingCode: null,
    );
    if (mode == WhatsappLinkMode.qr) Future.microtask(refresh);
  }

  void updatePhone(String value) => state = copyWhatsappLink(state, phone: value);

  Future<void> refresh() async {
    if (!ref.mounted) return;
    _cancel();
    final number = state.mode == WhatsappLinkMode.phone ? state.phone : null;
    if (number != null && whatsappLinkDigits(number).isEmpty) {
      state = whatsappLinkError(state, 'Nomor WhatsApp wajib diisi.');
      return;
    }
    final request = ref;
    final result = await request.read(whatsappLinkGatewayProvider).connect(number: number);
    if (!request.mounted) return;
    if (result.connected) return _connected();
    if (!result.waiting) {
      state = whatsappLinkError(
        state,
        result.code == 'invalid_number'
            ? 'Nomor tidak valid. Gunakan format 08...'
            : 'Koneksi belum tersedia. Coba lagi.',
      );
      return;
    }
    state = copyWhatsappLink(
      state,
      status: WhatsappLinkStatus.waiting,
      qr: result.qr,
      pairingCode: result.pairingCode,
    );
    _expiry = Timer(Duration(seconds: result.expiresInSeconds), _expire);
    _poll = Timer.periodic(const Duration(seconds: 3), (_) => check());
  }

  Future<void> check() async {
    if (!ref.mounted) return;
    final request = ref;
    final result = await request.read(whatsappLinkGatewayProvider).status();
    if (!request.mounted) return;
    if (result.connected) _connected();
  }

  void _connected() {
    _cancel();
    ref.read(whatsappConnectionProvider.notifier).apply(WaConnectionStatus.terhubung);
    state = idleWhatsappLink(WhatsappLinkStatus.connected);
  }

  void _expire() {
    _poll?.cancel();
    state = copyWhatsappLink(state, status: WhatsappLinkStatus.expired);
  }

  void _cancel() {
    _expiry?.cancel();
    _poll?.cancel();
  }
}

final whatsappLinkProvider = NotifierProvider.autoDispose<WhatsappLink, WhatsappLinkState>(
  WhatsappLink.new,
);
