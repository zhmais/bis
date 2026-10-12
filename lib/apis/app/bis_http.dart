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

  /// Reescreve URLs de mídia (fotos de produto) para o proxy same-origin na web.
  ///
  /// - Produção / IIS (app no ERP): troca só o host da página — `/bis_media` não existe no IIS.
  /// - Dev (`localhost` + porta diferente + `router.php`): faz proxy para buscar a imagem no remoto.
  ///
  /// Acessar o IIS via `localhost:8082` NÃO deve usar `/bis_media` (404): nesse caso app e
  /// `/bis_web/...` estão no mesmo site; basta reescrever o host como em produção.
  static String resolveMediaUrl(String? url) {
    final trimmed = (url ?? '').trim();
    if (trimmed.isEmpty || !kIsWeb) return trimmed;

    final remote = Settings.instance.remoteApiBase.trim();
    final page = Uri.base;

    Uri parsed;
    try {
      parsed = Uri.parse(trimmed);
    } catch (_) {
      return trimmed;
    }

    if (!parsed.hasScheme) {
      final base = remote.isNotEmpty ? remote : page.origin;
      final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
      parsed = Uri.parse('$base$path');
    }

    // Mesmo host/porta da página → direto.
    if (_sameAuthority(parsed, page)) {
      return _withAuthority(parsed, page).toString();
    }

    Uri? remoteUri;
    if (remote.isNotEmpty) {
      try {
        remoteUri = Uri.parse(remote);
      } catch (_) {
        remoteUri = null;
      }
    }

    final imageOnApiHost = remoteUri != null && _sameAuthority(parsed, remoteUri);
    final sameServerPort = _effectivePort(parsed) == _effectivePort(page);

    // Produção ou IIS no mesmo servidor (mesmo porta, mesmo que host seja localhost):
    // reescreve para o host da página — nunca /bis_media.
    final useSameOriginRewrite = !_isLocalDevProxy(page) || (imageOnApiHost && sameServerPort);
    if (useSameOriginRewrite) {
      if (imageOnApiHost || sameServerPort) {
        return _withAuthority(parsed, page).toString();
      }
      return parsed.toString();
    }

    // localhost + porta diferente + router.php: proxy only for images on the configured API host.
    if (!imageOnApiHost) return parsed.toString();

    final params = Map<String, String>.from(parsed.queryParameters);
    params[proxyQuery] = remote;

    if (parsed.path.startsWith('/bis_painel')) {
      return Uri(
        scheme: page.scheme,
        host: page.host,
        port: page.hasPort ? page.port : null,
        path: parsed.path,
        queryParameters: params,
      ).toString();
    }

    return Uri(
      scheme: page.scheme,
      host: page.host,
      port: page.hasPort ? page.port : null,
      path: '/bis_media',
      queryParameters: {
        'src': parsed.toString(),
        proxyQuery: remote,
      },
    ).toString();
  }

  static bool _isLocalDevProxy(Uri page) {
    final host = page.host.toLowerCase();
    return host == 'localhost' || host == '127.0.0.1' || host == '::1';
  }

  static int _effectivePort(Uri uri) {
    if (uri.hasPort) return uri.port;
    if (uri.scheme == 'https') return 443;
    if (uri.scheme == 'http') return 80;
    return 0;
  }

  static bool _sameAuthority(Uri a, Uri b) {
    if (a.host.isEmpty || b.host.isEmpty) return false;
    return a.host.toLowerCase() == b.host.toLowerCase() && _effectivePort(a) == _effectivePort(b);
  }

  static Uri _withAuthority(Uri uri, Uri authority) {
    return Uri(
      scheme: authority.scheme,
      host: authority.host,
      port: authority.hasPort ? authority.port : null,
      path: uri.path,
      query: uri.hasQuery ? uri.query : null,
      fragment: uri.hasFragment ? uri.fragment : null,
    );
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
