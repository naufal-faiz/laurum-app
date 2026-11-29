import 'package:laurum/core/services/auth_config.dart';
import 'package:laurum/core/services/auth_failure.dart';
import 'package:laurum/features/auth/data/auth_gateway.dart';
import 'package:laurum/features/auth/data/auth_identity.dart';
import 'package:laurum/features/auth/data/supabase_auth_events.dart';
import 'package:laurum/features/auth/data/supabase_auth_identity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthGateway with SupabaseAuthEvents implements AuthGateway {
  SupabaseAuthGateway(this._client, {this.solveCaptcha});
  final SupabaseClient _client;
  final Future<String?> Function()? solveCaptcha;
  GoTrueClient get _auth => _client.auth;

  Future<String?> _captchaToken() async {
    final solve = solveCaptcha;
    if (solve == null) return null;
    final token = await solve();
    if (token == null || token.isEmpty) throw const AuthFailure(AuthFailureKind.captcha);
    return token;
  }

  @override
  GoTrueClient get auth => _auth;

  @override
  AuthIdentity? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : authUserFromSupabase(user);
  }

  @override
  Future<bool> refreshUser() async => (await _auth.getUser()).user?.emailConfirmedAt != null;

  @override
  Future<AuthIdentity> signInWithPassword(String email, String password) async {
    final response = await _auth.signInWithPassword(
      email: normalizeAuthEmail(email),
      password: password,
      captchaToken: await _captchaToken(),
    );
    return _requireUser(response.user);
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async => _auth.signUp(
    email: normalizeAuthEmail(email),
    password: password,
    data: {'name': name.trim()},
    emailRedirectTo: authCallbackUri,
    captchaToken: await _captchaToken(),
  );

  @override
  Future<AuthIdentity> signInWithGoogleIdToken(String idToken) async {
    final response = await _auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      captchaToken: await _captchaToken(),
    );
    return _requireUser(response.user);
  }

  @override
  Future<AuthIdentity> updateProfile({required String name, required String phone}) async {
    final response = await _auth.updateUser(
      UserAttributes(data: {'name': name.trim(), 'phone': phone.trim()}),
    );
    return _requireUser(response.user);
  }

  @override
  Future<AuthIdentity> changePassword(String password) async {
    final response = await _auth.updateUser(UserAttributes(password: password));
    return _requireUser(response.user);
  }

  @override
  Future<void> sendPasswordReset(String email) async => _auth.resetPasswordForEmail(
    normalizeAuthEmail(email),
    redirectTo: authCallbackUri,
    captchaToken: await _captchaToken(),
  );

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> deleteAccount() async {
    try {
      await _client.functions.invoke(deleteAccountFunction);
    } on FunctionException catch (error) {
      throw AuthException('delete failed', statusCode: '${error.status}');
    }
    await _auth.signOut();
  }
}

const deleteAccountFunction = 'delete-account';

String normalizeAuthEmail(String email) => email.trim().toLowerCase();

AuthIdentity _requireUser(User? user) {
  if (user == null) throw const AuthException('missing user');
  return authUserFromSupabase(user);
}
