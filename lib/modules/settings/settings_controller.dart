import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/shared/models/app_settings.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class SettingsController {
  static const defaultHost = 'http://natuflores.ddns.com.br';
  static const defaultPort = '8082';

  final formKey = GlobalKey<FormState>();

  final hostController = TextEditingController(text: defaultHost);
  final portController = TextEditingController(text: defaultPort);

  AppSettings? settings;

  bool get isFirstAccess => settings?.id == null;

  String _hostOrDefault(String? host) {
    final value = host?.trim() ?? '';
    return value.isEmpty ? defaultHost : value;
  }

  String _portOrDefault(String? port) {
    final value = normalizePort(port ?? '');
    return value.isEmpty ? defaultPort : value;
  }

  Future<void> init(BuildContext context) async {
    settings = await AppSettingsRepository.instance.get();
    if (settings == null) {
      await showSettingsInfoDialog(context);
      settings = AppSettings(host: defaultHost, port: defaultPort);
    }
    hostController.text = _hostOrDefault(settings?.host);
    portController.text = _portOrDefault(settings?.port);
  }

  String? validateHost(String? value) {
    final host = value?.trim() ?? '';
    if (host.isEmpty) return 'O host não pode ser vazio';
    return null;
  }

  String? validatePort(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    final digits = raw.startsWith(':') ? raw.substring(1) : raw;
    if (digits.isEmpty || !RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Informe uma porta válida';
    }
    final port = int.tryParse(digits);
    if (port == null || port < 1 || port > 65535) {
      return 'Informe uma porta válida';
    }
    return null;
  }

  /// Retorna só os dígitos da porta (sem `:`). O `AppApi` adiciona o `:` na URL.
  String normalizePort(String port) {
    final trimmed = port.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.startsWith(':') ? trimmed.substring(1) : trimmed;
  }

  String get apiPreview {
    final host = hostController.text.trim();
    if (host.isEmpty) return '';
    final port = normalizePort(portController.text);
    final portPart = port.isEmpty ? '' : ':$port';
    return '$host$portPart/bis_painel/api';
  }

  void onChange({String? host, String? port}) => settings = settings!.copyWith(host: host, port: port);

  /// Persiste host/porta. Retorna `false` se a validação falhar.
  Future<bool> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;

    final host = hostController.text.trim();
    final port = normalizePort(portController.text);
    if (portController.text.trim() != port) {
      portController.text = port;
    }
    onChange(host: host, port: port);

    if (settings?.id == null) {
      settings = settings!.copyWith(id: Uuid().v1());
      await AppSettingsRepository.instance.insert(settings!);
    } else {
      await AppSettingsRepository.instance.update(settings!);
    }

    Settings.instance.replaceWithAppSettings(settings!);
    return true;
  }

  Future<void> showSettingsInfoDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialogWidget(
        title: '🚫Configurações',
        message:
            'Você está no primeiro acesso, por favor, informe os dados para conexão com o servidor. Solicite os valores corretos com a empresa.',
        positiveActionLabel: 'Ok',
        positiveAction: () => Navigator.pop(context),
      ),
    );
  }
}
