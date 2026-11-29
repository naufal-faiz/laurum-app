import 'package:laurum/core/persistence/token_store.dart';
import 'package:laurum/core/services/auth_config.dart';
import 'package:laurum/core/services/auth_service.dart';
import 'package:laurum/features/auth/data/google_token_source.dart';
import 'package:laurum/features/auth/data/supabase_auth_gateway.dart';
import 'package:laurum/features/auth/data/supabase_auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Real service for builds that passed [initializeSupabase].
AuthService supabaseAuthService(
  AuthConfig config, {
  bool recovery = false,
  Future<String?> Function()? solveCaptcha,
}) {
  final service = SupabaseAuthService(
    SupabaseAuthGateway(Supabase.instance.client, solveCaptcha: solveCaptcha),
    GoogleSignInTokenSource(config.googleWebClientId),
    recoveryStore: const FlutterSecureTokenStore(),
  );
  service.watchRecovery(active: recovery);
  return service;
}
