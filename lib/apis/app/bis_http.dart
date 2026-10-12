import 'dart:convert';

import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Cliente HTTP do app. Na web, usa o proxy same-origin (`web/router.php`)
/// e envia o host configurado por query `bis_api_base` (+ header).
class BisHttp {
  BisHttp._();

  static final http.Client client = _BisClient();

  static const proxyHeader = 'X-BIS-API-Base';
  static const proxyQuery = 'bis_api_base';

  /// Garante host/porta do banco em memória (hot reload / refresh).
  static Future<void> ensureSettingsLoaded() async {
    if (!kIsWeb) return;
    if (Settings.instance.remoteApiBase.isNotEmpty) return;
    final stored = await AppSettingsRepository.instance.get();
    if (stored != null) {
      Settings.instance.replaceWithAppSettings(stored);
    }
  }

  /// Acrescenta o alvo do proxy na URI (web).
  static Uri withProxyTarget(Uri url) {
    if (!kIsWeb) return url;
    final base = Settings.instance.remoteApiBase;
    if (base.isEmpty) return url;
    final params = Map<String, String>.from(url.queryParameters);
    params[proxyQuery] = base;
    return url.replace(queryParameters: params);
  }

  static Map<String, String> proxyHeaders() {
    if (!kIsWeb) return const {};
    final base = Settings.instance.remoteApiBase;
    if (base.isEmpty) return const {};
    return {proxyHeader: base};
  }

  static Map<String, String> mergeHeaders(Map<String, String>? headers) {
    return {...proxyHeaders(), ...?headers};
  }

  static Future<http.Response> get(Uri url, {Map<String, String>? headers}) async {
    await ensureSettingsLoaded();
    return client.get(withProxyTarget(url), headers: mergeHeaders(headers));
  }

  static Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) async {
    await ensureSettingsLoaded();
    return client.post(withProxyTarget(url), headers: mergeHeaders(headers), body: body, encoding: encoding);
  }
}

class _BisClient extends http.BaseClient {
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (kIsWeb) {
      final base = Settings.instance.remoteApiBase;
      if (base.isNotEmpty) {
        request.headers.putIfAbsent(BisHttp.proxyHeader, () => base);
      }
    }
    return _inner.send(request);
  }
}
