import 'dart:convert';
import 'dart:io';

import 'package:laurum/core/services/auth_config.dart';

Future<T> withStagingSupabaseTls<T>(
  AuthConfig config,
  Future<T> Function() initialize,
) {
  const certificate = String.fromEnvironment('AUTH_STAGING_CA');
  if (certificate.isEmpty) return initialize();
  if (authCallbackScheme != 'laurum-staging-beta' ||
      config.supabaseUrl != 'https://127.0.0.1:55331') {
    throw StateError('A private CA is only supported by the local staging build');
  }
  final trust = SecurityContext()..setTrustedCertificatesBytes(base64Decode(certificate));
  return HttpOverrides.runWithHttpOverrides(initialize, _StagingHttpOverrides(trust));
}

class _StagingHttpOverrides extends HttpOverrides {
  _StagingHttpOverrides(this.trust);

  final SecurityContext trust;

  @override
  HttpClient createHttpClient(SecurityContext? context) => super.createHttpClient(trust);
}
