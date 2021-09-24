// host: http://189.5.164.23
// port: 8081
import 'package:bis/apis/app/app_api.dart';
import 'package:bis/database/repositories/settings_repository.dart';
import 'package:bis/shared/models/settings.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:flutter/material.dart';

class SettingsController {
  final formKey = GlobalKey<FormState>();

  final hostController = TextEditingController();
  final portController = TextEditingController();

  Settings? settings;

  Future<void> init(BuildContext context) async {
    settings = await SettingsRepository.instance.get();
    if (settings == null) {
      await showSettingsInfoDialog(context);
      settings = Settings(host: '', port: '');
    } else {
      hostController.text = settings!.host;
      portController.text = settings!.port;
    }
  }

  String? validateHost(String? value) =>
      value?.isEmpty ?? true ? 'O hosto não pode ser vazio' : null;

  void onChange({String? host, String? port}) =>
      settings = settings!.copyWith(host: host, port: port);

  Future<void> save() async {
    await SettingsRepository.instance.insertOrUpdate(settings!);
    AppApi.instance.updateSettings(settings!);
  }

  showSettingsInfoDialog(BuildContext context) async {
    await showDialog(
        context: context,
        builder: (_) => AlertDialogWidget(
            title: 'Configurações',
            message:
                'Você está no primeiro acesso, por favor, informe os dados para conexão com o servidor. Solicite os valores corretos com a empresa.',
            positiveActionLabel: 'Ok',
            positiveAction: () => Navigator.pop(context)));
  }
}
