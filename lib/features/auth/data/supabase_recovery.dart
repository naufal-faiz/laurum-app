import 'package:laurum/core/persistence/token_store.dart';
import 'package:laurum/core/services/auth_failure.dart';
import 'package:laurum/core/services/auth_service.dart';
import 'package:laurum/features/auth/data/auth_error_mapping.dart';
import 'package:laurum/features/auth/data/auth_gateway.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Recovery links open a valid session that must set a new password first.
/// The flag lives in the service so the router sees it through [AuthService].
mixin SupabaseRecovery implements AuthService {
  AuthGateway get gateway;
  TokenStore? get recoveryStore;
  bool _recovering = false;

  void watchRecovery({bool active = false}) {
    _recovering = active;
    gateway.recoveryEvents.listen((_) => _recovering = true);
  }

  @override
  bool get recovering => _recovering && gateway.currentUser != null;

  @override
  Future<bool> verifyRecoveryCode(String email, String code) async {
    if (gateway.currentUser != null) return false;
    _recovering = true;
    try {
      await recoveryStore?.write(recoveryPendingKey, 'true');
      await gateway.verifyRecoveryCode(email, code);
      return recovering;
    } on AuthException catch (error) {
      _recovering = false;
      if (error.code == 'otp_expired') return false;
      final failure = classifyAuthError(error);
      if (failure != null) throw AuthFailure(failure);
      return false;
    } finally {
      if (gateway.currentUser == null) await clearRecovery();
    }
  }

  /// No old password is asked: the recovery session already proves ownership.
  @override
  Future<void> setRecoveredPassword(String password) async {
    if (!recovering) throw const AuthFailure(AuthFailureKind.unavailable);
    try {
      await gateway.changePassword(password);
    } on AuthException catch (error) {
      throw failureFor(error);
    }
    await clearRecovery();
  }

  Future<void> clearRecovery() async {
    await recoveryStore?.delete(recoveryPendingKey);
    _recovering = false;
  }
}
