import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:laurum/core/services/auth_failure.dart';
import 'package:laurum/features/auth/data/supabase_auth_gateway.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('the real gateway sends a fresh CAPTCHA token on protected requests', () async {
    final received = <(String, String?)>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      final body = jsonDecode(await utf8.decoder.bind(request).join()) as Map;
      final security = body['gotrue_meta_security'] as Map?;
      received.add((request.uri.path, security?['captcha_token'] as String?));
      request.response
        ..statusCode = 400
        ..headers.contentType = ContentType.json
        ..write('{"code":400,"error_code":"captcha_failed","msg":"Invalid CAPTCHA"}');
      await request.response.close();
    });
    final client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'test-public-key',
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    addTearDown(client.dispose);
    var count = 0;
    final gateway = SupabaseAuthGateway(client, solveCaptcha: () async => 'token-${++count}');
    const email = 'tester@example.test';
    const password = 'TestPassword123!';

    await expectLater(gateway.signInWithPassword(email, password), throwsA(isA<AuthException>()));
    await expectLater(
      gateway.signUp(email: email, password: password, name: 'Staging'),
      throwsA(isA<AuthException>()),
    );
    await expectLater(gateway.sendPasswordReset(email), throwsA(isA<AuthException>()));
    await expectLater(gateway.signInWithGoogleIdToken('fixture'), throwsA(isA<AuthException>()));
    expect(received, [
      ('/auth/v1/token', 'token-1'),
      ('/auth/v1/signup', 'token-2'),
      ('/auth/v1/recover', 'token-3'),
      ('/auth/v1/token', 'token-4'),
    ]);

    final cancelled = SupabaseAuthGateway(client, solveCaptcha: () async => null);
    await expectLater(
      cancelled.signInWithPassword(email, password),
      throwsA(isA<AuthFailure>().having((error) => error.kind, 'kind', AuthFailureKind.captcha)),
    );
    expect(received, hasLength(4));
  });
}
