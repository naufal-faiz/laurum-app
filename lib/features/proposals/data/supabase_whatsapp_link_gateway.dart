import 'dart:convert';

import 'package:laurum/core/services/whatsapp_link_gateway.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Calls the owner Edge Functions; the handler verifies the session JWT.
class SupabaseWhatsappLinkGateway implements WhatsappLinkGateway {
  SupabaseWhatsappLinkGateway(this._client);

  final SupabaseClient _client;

  @override
  bool get initiallyConnected => false;

  @override
  Future<WaConnectResult> connect({String? number}) async {
    try {
      final response = await _client.functions.invoke(
        'wa-connect',
        body: {if (number != null && number.isNotEmpty) 'number': number},
      );
      return _connectFrom(response.data);
    } on FunctionException catch (error) {
      return _connectFrom(error.details);
    } catch (_) {
      return const WaConnectResult(code: 'unavailable');
    }
  }

  @override
  Future<WaStatusResult> status() async {
    try {
      final response = await _client.functions.invoke('wa-status');
      return _statusFrom(response.data);
    } on FunctionException catch (error) {
      return _statusFrom(error.details);
    } catch (_) {
      return const WaStatusResult(code: 'unavailable', status: WaConnectionStatus.belum);
    }
  }

  @override
  Future<bool> disconnect() async {
    try {
      final response = await _client.functions.invoke('wa-disconnect');
      final code = _map(response.data)['code'];
      return code == 'ok' || code == 'no_connection';
    } on FunctionException catch (error) {
      return _map(error.details)['code'] == 'no_connection';
    } catch (_) {
      return false;
    }
  }
}

/// Builds the real gateway from the initialized client; keeps
/// `supabase_flutter` out of `main.dart` (rule 19).
WhatsappLinkGateway supabaseWhatsappLinkGateway() =>
    SupabaseWhatsappLinkGateway(Supabase.instance.client);

Map<String, dynamic> _map(Object? data) {
  if (data is Map) return Map<String, dynamic>.from(data);
  if (data is String && data.isNotEmpty) {
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      /* Upstream bodies are never surfaced. */
    }
  }
  return const {};
}

WaConnectResult _connectFrom(Object? data) {
  final map = _map(data);
  final code = map['code'] is String ? map['code'] as String : 'unavailable';
  return WaConnectResult(
    code: code,
    qr: map['qr'] is String ? map['qr'] as String : null,
    pairingCode: map['pairingCode'] is String ? map['pairingCode'] as String : null,
    expiresInSeconds: map['expiresInSeconds'] is int ? map['expiresInSeconds'] as int : 60,
  );
}

WaStatusResult _statusFrom(Object? data) {
  final map = _map(data);
  final code = map['code'] is String ? map['code'] as String : 'unavailable';
  final status = switch (map['status']) {
    'terhubung' => WaConnectionStatus.terhubung,
    'menunggu' => WaConnectionStatus.menunggu,
    'terputus' => WaConnectionStatus.terputus,
    _ => WaConnectionStatus.belum,
  };
  final phone = map['phone'];
  return WaStatusResult(
    code: code,
    status: status,
    phone: phone is String && phone.isNotEmpty ? phone : null,
  );
}
