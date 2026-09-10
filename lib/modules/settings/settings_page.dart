import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/settings/settings_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/keyboard_overlay/keyboard_overlay.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final controller = SettingsController();
  final portFocusNode = FocusNode();

  @override
  void initState() {
    if (isIOS) {
      portFocusNode.addListener(() {
        if (portFocusNode.hasFocus) {
          KeyboardOverlay.showOverlay(context);
        } else {
          KeyboardOverlay.removeOverlay();
        }
      });
    }
    super.initState();
  }

  @override
  void dispose() {
    portFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarWidget(title: 'Configurações'),
      body: FutureBuilder(
        future: controller.init(context),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                child: Column(
                  children: [
                    TextFormField(
                      controller: controller.hostController,
                      style: TextStyles.input,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Host',
                        labelStyle: TextStyles.inputLabel,
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                      ),
                      onChanged: (value) => controller.onChange(host: value),
                    ),
                    TextFormField(
                      controller: controller.portController,
                      focusNode: portFocusNode,
                      style: TextStyles.input,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'Porta',
                        labelStyle: TextStyles.inputLabel,
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                      ),
                      onChanged: (value) => controller.onChange(port: value),
                    ),
                  ],
                ),
              ),
            );
          } else {
            return Container();
          }
        },
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.stroke,
          ),
          SafeArea(child: buildButtons())
        ],
      ),
    );
  }

  SetLabelButtons buildButtons() {
    if (controller.settings == null) {
      return SetLabelButtons(
          enablePrimaryColor: true,
          labelPrimary: "Salvar",
          onTapPrimary: () async {
            await controller.save();
            Navigator.pushReplacementNamed(context, '/login');
          },
          showSecondary: false,
          labelSecondary: '',
          onTapSecondary: () {});
    } else {
      return SetLabelButtons(
        enableSecondaryColor: true,
        labelPrimary: "Cancelar",
        onTapPrimary: () {
          Navigator.pop(context);
        },
        labelSecondary: "Salvar",
        onTapSecondary: () async {
          await controller.save();
          Navigator.pushReplacementNamed(context, '/login');
        },
      );
    }
  }
}
