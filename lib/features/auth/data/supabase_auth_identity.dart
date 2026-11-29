import 'package:laurum/features/auth/data/auth_identity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

AuthIdentity authUserFromSupabase(User user) {
  final metadata = user.userMetadata ?? const <String, dynamic>{};
  final providers = (user.identities ?? const <UserIdentity>[])
      .map((identity) => identity.provider)
      .toSet();
  return AuthIdentity(
    id: user.id,
    email: user.email ?? '',
    name: _text(metadata['name']),
    phone: _text(metadata['phone']),
    emailConfirmed: user.emailConfirmedAt != null,
    usesPassword: providers.contains('email'),
    googleLinked: providers.contains('google'),
  );
}

String _text(Object? value) => value is String ? value : '';
