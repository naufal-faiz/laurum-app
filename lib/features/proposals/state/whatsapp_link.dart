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
  bool _polling = false;
  int _codeGeneration = 0;

  @override
  WhatsappLinkState build() {
    ref.watch(accountIdentityProvider);
    ref.onDispose(_cancel);
    final connected = ref.read(whatsappConnectionProvider).connected;
    if (!connected) {
      final request = ref;
      Future.microtask(() async {
        if (request.mounted) await refresh();
      });
    }
    return idleWhatsappLink(connected ? WhatsappLinkStatus.connected : WhatsappLinkStatus.waiting);
  }

  void selectMode(WhatsappLinkMode mode) {
    if (state.mode == mode || state.activity != WhatsappLinkActivity.idle) return;
    _codeGeneration++;
    _cancel();
    state = resetWhatsappLinkCode(state, mode: mode);
    if (mode == WhatsappLinkMode.qr) unawaited(refresh());
  }

  void updatePhone(String value) {
    if (state.phone == value || state.activity != WhatsappLinkActivity.idle) return;
    _codeGeneration++;
    _cancel();
    state = resetWhatsappLinkCode(state, phone: value);
  }

  Future<void> refresh() async {
    if (!ref.mounted || state.activity != WhatsappLinkActivity.idle) return;
    _codeGeneration++;
    _cancel();
    final number = state.mode == WhatsappLinkMode.phone ? state.phone : null;
    if (number != null && whatsappLinkDigits(number).isEmpty) {
      state = whatsappLinkError(state, 'Nomor WhatsApp wajib diisi.');
      return;
    }
    final request = ref;
    state = copyWhatsappLink(state, activity: WhatsappLinkActivity.loadingCode);
    final result = await request.read(whatsappLinkGatewayProvider).connect(number: number);
    if (!request.mounted) return;
    if (result.connected) return _connected(phone: number);
    state = whatsappLinkCodeResult(state, result);
    if (!result.waiting) return;
    _expiry = Timer(Duration(seconds: result.expiresInSeconds), _expire);
    _poll = Timer.periodic(const Duration(seconds: 3), (_) => check(silent: true));
  }

  Future<void> check({bool silent = false}) async {
    if (!ref.mounted || state.activity != WhatsappLinkActivity.idle || (silent && _polling)) return;
    final request = ref;
    final generation = _codeGeneration;
    if (silent) {
      _polling = true;
    } else {
      state = copyWhatsappLink(state, activity: WhatsappLinkActivity.checking);
    }
    final result = await request.read(whatsappLinkGatewayProvider).status();
    if (silent) _polling = false;
    if (!request.mounted || generation != _codeGeneration) return;
    if (silent && state.activity != WhatsappLinkActivity.idle) return;
    if (result.connected) return _connected(phone: result.phone);
    if (!silent) {
      state = copyWhatsappLink(
        state,
        activity: WhatsappLinkActivity.idle,
        error: result.ok ? null : 'Koneksi belum bisa diperiksa. Coba lagi.',
      );
    }
  }

  void _connected({String? phone}) {
    _cancel();
    ref.read(whatsappConnectionProvider.notifier).apply(WaConnectionStatus.terhubung, phone: phone);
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
