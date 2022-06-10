import 'package:bis/database/repositories/app_settings_repository.dart';
import 'package:bis/shared/models/app_settings.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class SettingsController {
  final formKey = GlobalKey<FormState>();

  final hostController = TextEditingController();
  final portController = TextEditingController();

  AppSettings? settings;

  Future<void> init(BuildContext context) async {
    settings = await AppSettingsRepository.instance.get();
    if (settings == null) {
      await showSettingsInfoDialog(context);
      settings = AppSettings();
      hostController.text = 'http://natuflores.minhaempresa.tv';
      portController.text = '8082';
    } else {
      hostController.text = settings?.host ?? '';
      portController.text = settings?.port ?? '';
    }
  }

  String? validateHost(String? value) => value?.isEmpty ?? true ? 'O host não pode ser vazio' : null;

  void onChange({String? host, String? port}) => settings = settings!.copyWith(host: host, port: port);

  Future<void> save() async {
    //Força salvar a porta e o host
    onChange(host: hostController.text, port: portController.text);

    if (settings?.id == null) {
      settings = settings!.copyWith(id: Uuid().v1());
      await AppSettingsRepository.instance.insert(settings!);
    } else {
      await AppSettingsRepository.instance.update(settings!);
    }

    Settings.instance.replaceWithAppSettings(settings!);
  }

  showSettingsInfoDialog(BuildContext context) async {
    await showDialog(context: context, builder: (_) => AlertDialogWidget(title: '🚫Configurações', message: 'Você está no primeiro acesso, por favor, informe os dados para conexão com o servidor. Solicite os valores corretos com a empresa.', positiveActionLabel: 'Ok', positiveAction: () => Navigator.pop(context)));
  }
}
