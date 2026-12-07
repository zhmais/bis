import 'package:bis/modules/settings/settings_controller.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils/platform_info.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/app_bottom_bar/app_bottom_bar.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:bis/shared/widgets/input_text/input_text.dart';
import 'package:bis/shared/widgets/keyboard_overlay/keyboard_overlay.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final controller = SettingsController();
  final portFocusNode = FocusNode();
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _loadSettings();
    if (isIOS) {
      portFocusNode.addListener(() {
        if (portFocusNode.hasFocus) {
          KeyboardOverlay.showOverlay(context);
        } else {
          KeyboardOverlay.removeOverlay();
        }
      });
    }
    if (kIsWeb) {
      controller.hostController.addListener(_onPreviewChanged);
      controller.portController.addListener(_onPreviewChanged);
    }
  }

  Future<void> _loadSettings() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    await controller.init(context);
    if (mounted) setState(() {});
  }

  void _onPreviewChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    if (kIsWeb) {
      controller.hostController.removeListener(_onPreviewChanged);
      controller.portController.removeListener(_onPreviewChanged);
    }
    portFocusNode.dispose();
    super.dispose();
  }

  Future<void> _saveAndGoLogin() async {
    final ok = await controller.save();
    if (!ok || !mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return _buildWeb(context);
    return _buildMobile(context);
  }

  Widget _buildWeb(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder(
        future: _initFuture,
        builder: (_, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Configurações',
                          style: GoogleFonts.lexendDeca(
                            fontSize: 32,
                            fontWeight: FontWeight.w500,
                            color: AppColors.heading,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Informe o endereço do servidor BIS. Na web, o app usa o proxy local (sem CORS).',
                          style: TextStyles.listContent,
                        ),
                        const SizedBox(height: 28),
                        InputText.largeTitle(
                          controller: controller.hostController,
                          validator: controller.validateHost,
                          title: 'Host',
                          hintText: 'http://natuflores.ddns.com.br',
                          inputType: TextInputType.url,
                          inputAction: TextInputAction.next,
                        ),
                        InputText.largeTitle(
                          controller: controller.portController,
                          validator: controller.validatePort,
                          title: 'Porta',
                          hintText: '8082',
                          inputType: TextInputType.number,
                          inputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _saveAndGoLogin(),
                        ),
                        if (controller.apiPreview.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Servidor BIS',
                            style: TextStyles.inputTitle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            controller.apiPreview,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.paoloVeroneseGreen,
                            ),
                          ),
                        ],
                        const SizedBox(height: 28),
                        ElevatedButton(
                          onPressed: _saveAndGoLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.caribbeanGreen,
                            foregroundColor: Colors.white,
                            textStyle: TextStyles.buttonBackground,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Salvar'),
                        ),
                        if (!controller.isFirstAccess)
                          Align(
                            alignment: Alignment.center,
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                'Cancelar',
                                style: TextStyle(fontSize: 14, color: Color(0xFF767775)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMobile(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarWidget(title: 'Configurações'),
      body: FutureBuilder(
        future: _initFuture,
        builder: (_, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final form = Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: controller.formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: controller.hostController,
                    style: TextStyles.input,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.next,
                    validator: controller.validateHost,
                    decoration: InputDecoration(
                      labelText: 'Host',
                      labelStyle: TextStyles.inputLabel,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      border: const OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.stroke),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppColors.paoloVeroneseGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                    onChanged: (value) => controller.onChange(host: value),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: controller.portController,
                    focusNode: portFocusNode,
                    style: TextStyles.input,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    validator: controller.validatePort,
                    decoration: InputDecoration(
                      labelText: 'Porta',
                      labelStyle: TextStyles.inputLabel,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      border: const OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.stroke),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppColors.paoloVeroneseGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                    onChanged: (value) => controller.onChange(port: value),
                    onFieldSubmitted: (_) => _saveAndGoLogin(),
                  ),
                ],
              ),
            ),
          );
          if (!DesktopMetrics.active) return form;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: form,
            ),
          );
        },
      ),
      bottomNavigationBar: AppBottomBar(
        children: [_buildMobileButtons()],
      ),
    );
  }

  Widget _buildMobileButtons() {
    if (controller.isFirstAccess) {
      return SetLabelButtons(
        enablePrimaryColor: true,
        labelPrimary: 'Salvar',
        onTapPrimary: _saveAndGoLogin,
        showSecondary: false,
        labelSecondary: '',
        onTapSecondary: () {},
      );
    }
    return SetLabelButtons(
      enableSecondaryColor: true,
      labelPrimary: 'Cancelar',
      onTapPrimary: () {
        Navigator.pop(context);
      },
      labelSecondary: 'Salvar',
      onTapSecondary: _saveAndGoLogin,
    );
  }
}
