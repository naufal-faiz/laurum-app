import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laurum/core/services/service_providers.dart';
import 'package:laurum/features/auth/state/auth_error.dart';
import 'package:laurum/features/auth/state/auth_session.dart';
import 'package:laurum/features/auth/state/auth_validation.dart';
import 'package:laurum/features/auth/state/password_reset_view.dart';
import 'package:laurum/features/shell/state/shell_state.dart';

// Keep the cooldown across navigation; dispose cancels its timer.
final passwordResetProvider = NotifierProvider<PasswordReset, PasswordResetView>(PasswordReset.new);

class PasswordReset extends Notifier<PasswordResetView> {
  Timer? _timer;
  DateTime? _sentAt;
  int _ticks = 0;
  String _code = '';
  @override
  PasswordResetView build() {
    _timer?.cancel();
    _timer = null;
    _sentAt = null;
    _ticks = 0;
    _code = '';
    ref.onDispose(() => _timer?.cancel());
    return const PasswordResetView();
  }

  void email(String value) {
    if (!state.busy) state = state.copyWith(email: value, sent: false);
  }

  void code(String value) => _code = value;

  void editEmail() {
    if (state.busy) return;
    _code = '';
    state = state.copyWith(sent: false);
  }

  Future<void> verify() async {
    if (state.busy || !state.sent) return;
    if (!RegExp(r'^(?:\d{6}|\d{8})$').hasMatch(_code)) {
      state = state.copyWith(error: 'Masukkan kode verifikasi dari email.');
      return;
    }
    state = state.copyWith(busy: true);
    final ok = await ref.read(authSessionProvider.notifier).verifyRecoveryCode(state.email, _code);
    if (ok) _code = '';
    if (!ref.mounted) return;
    state = state.copyWith(
      busy: false,
      sent: !ok,
      error: ok ? null : 'Kode tidak dapat diverifikasi. Periksa kode atau kirim ulang.',
    );
  }

  int _remaining() => _sentAt == null
      ? 0
      : resetWaitSeconds(_sentAt!, ref.read(businessClockProvider)(), ticks: _ticks);
  void refreshCooldown() {
    state = state.copyWith(
      remaining: _remaining(),
      error: state.error,
      emailError: state.emailError,
    );
    if (state.remaining == 0) _timer?.cancel();
  }

  Future<bool> submit() async {
    if (state.busy || _remaining() > 0) return false;
    final error = authEmailError(state.email);
    if (error != null) {
      state = state.copyWith(emailError: error);
      return false;
    }
    state = state.copyWith(busy: true);
    try {
      await ref.read(authServiceProvider).sendPasswordReset(state.email.trim().toLowerCase());
      if (!ref.mounted) return false;
      _sentAt = ref.read(businessClockProvider)();
      _ticks = 0;
      state = state.copyWith(busy: false, sent: true, remaining: 60);
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        _ticks++;
        refreshCooldown();
      });
      return true;
    } catch (error) {
      if (ref.mounted) state = state.copyWith(busy: false, error: authErrorMessage(error));
      return false;
    }
  }
}
