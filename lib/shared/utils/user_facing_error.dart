import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Traduz exceções, status HTTP e textos técnicos em mensagens amigáveis.
///
/// Use nas respostas de API e nas telas que exibem erro ao usuário.
/// Mantém mensagens humanas vindas do servidor; oculta stack traces, corpos
/// HTML, `HTTP n` e textos de `SocketException` / `XMLHttpRequest`.
class UserFacingError {
  UserFacingError._();

  static const generic =
      'Algo deu errado. Tente novamente. Se o problema continuar, fale com o suporte.';
  static const connection =
      'Não foi possível conectar. Verifique a internet e a configuração do servidor e tente novamente.';
  static const timeout =
      'A conexão demorou demais. Verifique a internet e tente novamente.';
  static const offline =
      'Sem conexão com a internet. Verifique o Wi‑Fi ou os dados móveis e tente novamente.';
  static const unauthorized =
      'Sua sessão expirou ou você não tem permissão. Faça login novamente.';
  static const serverUnavailable =
      'O servidor está temporariamente indisponível. Tente novamente em alguns minutos.';
  static const invalidResponse =
      'Recebemos uma resposta inválida do servidor. Se o problema continuar, fale com o suporte.';
  static const requestFailed =
      'Não foi possível concluir a solicitação. Verifique os dados e a conexão e tente novamente.';
  static const loginFailed =
      'Não foi possível entrar. Verifique usuário, senha e conexão. Se o problema continuar, fale com o suporte.';
  static const recoveryFailed =
      'Não foi possível recuperar a senha. Verifique a conexão e tente novamente. Se o problema continuar, fale com o suporte.';
  static const orderSendFailed =
      'Não foi possível enviar o pedido. Você pode salvar o rascunho e tentar novamente depois.';
  static const customerSaveFailed =
      'Não foi possível salvar o cliente. Verifique os dados e a conexão e tente novamente.';
  static const imageSendFailed =
      'Não foi possível enviar a foto. Tente novamente.';
  static const financialLoadFailed =
      'Não foi possível carregar os títulos. Verifique a conexão e tente novamente.';
  static const imageLoadFailed = 'Não foi possível carregar a imagem.';
  static const cepFailed =
      'Não foi possível consultar o CEP. Verifique o número e a conexão e tente novamente.';
  static const cnpjFailed =
      'Não foi possível consultar o CNPJ. Verifique o número e a conexão e tente novamente.';

  /// Converte qualquer erro (exceção, string, Response) em texto para a UI.
  static String message(
    Object? error, {
    String? fallback,
    int? statusCode,
    String? apiMessage,
  }) {
    final fromApi = sanitize(apiMessage);
    if (fromApi != null) return fromApi;

    if (statusCode != null) {
      final fromStatus = fromStatusCode(statusCode);
      if (fromStatus != null) return fromStatus;
    }

    if (error is http.Response) {
      return fromHttp(statusCode: error.statusCode, body: error.body, fallback: fallback);
    }

    if (error != null) {
      final mapped = fromException(error, fallback: null);
      if (mapped != null) return mapped;
    }

    return fallback ?? generic;
  }

  /// Mensagem a partir de status HTTP (+ corpo opcional com message da API).
  static String fromHttp({
    int? statusCode,
    String? body,
    String? fallback,
  }) {
    final decoded = decodeApiMessage(body);
    final sanitized = sanitize(decoded);
    if (sanitized != null) return sanitized;

    final fromStatus = fromStatusCode(statusCode);
    if (fromStatus != null) return fromStatus;

    return fallback ?? requestFailed;
  }

  /// Mensagem a partir de exceção de rede / timeout / parse.
  static String? fromException(Object error, {String? fallback}) {
    if (error is TimeoutException) {
      return timeout;
    }

    final text = error.toString();
    final lower = text.toLowerCase();

    if (_looksOffline(lower)) return offline;
    if (_looksTimeout(lower)) return timeout;
    if (_looksUnauthorized(lower)) return unauthorized;
    if (_looksConnection(lower)) return connection;
    if (_looksParse(lower)) return invalidResponse;

    if (looksTechnical(text)) {
      return fallback;
    }

    final cleaned = _stripExceptionPrefix(text).trim();
    if (cleaned.isEmpty) return fallback;
    if (looksTechnical(cleaned)) return fallback;
    return cleaned;
  }

  static String? fromStatusCode(int? statusCode) {
    if (statusCode == null || statusCode == 0) return null;
    if (statusCode == 401 || statusCode == 403) return unauthorized;
    if (statusCode >= 500) return serverUnavailable;
    if (statusCode == 404) {
      return 'O recurso solicitado não foi encontrado. Verifique a configuração e tente novamente.';
    }
    if (statusCode >= 400) return requestFailed;
    return null;
  }

  /// Mantém texto humano; descarta trechos técnicos.
  static String? sanitize(String? raw, {String? fallback}) {
    if (raw == null) return fallback;
    var text = raw.trim();
    if (text.isEmpty) return fallback;

    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    text = _stripHttpSuffix(text);

    if (looksTechnical(text)) return fallback;
    return text;
  }

  /// Junta message + details sem vazar exceção / HTTP cru.
  static String combine({
    String? message,
    String? details,
    String? fallback,
  }) {
    final primary = sanitize(message);
    final secondary = sanitize(details);

    if (primary != null && secondary != null && primary != secondary) {
      return '$primary\n$secondary';
    }
    return primary ?? secondary ?? fallback ?? generic;
  }

  /// Extrai `message`/`mensagem`/`erro` de um body JSON, ou null.
  static String? decodeApiMessage(String? body) {
    if (body == null) return null;
    final trimmed = body.trim();
    if (trimmed.isEmpty) return null;

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is String) return decoded.trim().isEmpty ? null : decoded.trim();
      if (decoded is Map) {
        final message = decoded['message'] ??
            decoded['mensagem'] ??
            decoded['erro'] ??
            decoded['error'] ??
            decoded['msg'] ??
            decoded['details'];
        if (message != null) {
          final text = message.toString().trim();
          if (text.isNotEmpty) return text;
        }
      }
    } catch (_) {}

    if (looksTechnical(trimmed)) return null;
    return trimmed;
  }

  static bool looksTechnical(String text) {
    final t = text.trim();
    if (t.isEmpty) return true;

    final lower = t.toLowerCase();

    if (t.startsWith('<!DOCTYPE') || t.startsWith('<html') || lower.contains('<html')) {
      return true;
    }
    if (RegExp(r'\bHTTP\s*\d{3}\b', caseSensitive: false).hasMatch(t)) return true;
    if (RegExp(r'\b(GET|POST|PUT|DELETE|PATCH)\s+/').hasMatch(t)) return true;
    if (lower.contains('socketexception') ||
        lower.contains('timeoutexception') ||
        lower.contains('clientexception') ||
        lower.contains('handshakeexception') ||
        lower.contains('httpexception') ||
        lower.contains('xmlhttprequest') ||
        lower.contains('failed host lookup') ||
        lower.contains('connection refused') ||
        lower.contains('connection reset') ||
        lower.contains('network is unreachable') ||
        lower.contains('software caused connection abort') ||
        lower.contains('os error') ||
        lower.contains('errno =') ||
        lower.contains('call failed') ||
        lower.contains('stack trace') ||
        lower.contains('#0 ') ||
        lower.contains('formatexception') ||
        lower.contains('typeerror') ||
        lower.contains('nosuchmethoderror')) {
      return true;
    }
    if (RegExp(r'^Exception:', caseSensitive: false).hasMatch(t)) return true;
    if (t.length > 280 && !t.contains(' ')) return true;
    return false;
  }

  static String _stripExceptionPrefix(String text) {
    return text
        .replaceFirst(RegExp(r'^Exception:\s*', caseSensitive: false), '')
        .replaceFirst(RegExp(r'^Error:\s*', caseSensitive: false), '');
  }

  static String _stripHttpSuffix(String text) {
    return text
        .replaceAll(RegExp(r'\s*\(HTTP\s*\d{3}\)\s*', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\s*HTTP\s*\d{3}\s*:?\s*', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool _looksOffline(String lower) =>
      lower.contains('socketexception') ||
      lower.contains('failed host lookup') ||
      lower.contains('network is unreachable') ||
      lower.contains('no address associated') ||
      lower.contains('network_error') ||
      lower.contains('failed to fetch') ||
      (lower.contains('xmlhttprequest') && lower.contains('error'));

  static bool _looksTimeout(String lower) =>
      lower.contains('timeout') || lower.contains('timed out');

  static bool _looksUnauthorized(String lower) =>
      lower.contains('unauthorized') ||
      lower.contains('forbidden') ||
      RegExp(r'\bhttp\s*401\b').hasMatch(lower) ||
      RegExp(r'\bhttp\s*403\b').hasMatch(lower);

  static bool _looksConnection(String lower) =>
      lower.contains('connection refused') ||
      lower.contains('connection reset') ||
      lower.contains('connection closed') ||
      lower.contains('handshakeexception') ||
      lower.contains('clientexception') ||
      lower.contains('httpexception');

  static bool _looksParse(String lower) =>
      lower.contains('formatexception') ||
      lower.contains('type \'string\' is not a subtype') ||
      lower.contains('unexpected character') ||
      lower.contains('jsondecode') ||
      lower.contains('is not valid json');
}
