import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/login/login_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_images.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/input_text/input_text.dart';
import 'package:bis/shared/widgets/shake_widget/shake_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final controller = LoginController();
  final shakeController = ShakeController();

  Future<void> _onFormError() async {
    if (!mounted) return;
    setState(() {});
    shakeController.shake();
    await Future<void>.delayed(const Duration(milliseconds: 480));
  }

  Future<void> _submit() async {
    await controller.login(context, onFormError: _onFormError);
    if (mounted) setState(() {});
  }

  void _onFieldChanged(String _) {
    // Só reconstrói se o highlight de erro de autenticação for limpo.
    if (controller.clearCredentialsError() && mounted) {
      setState(() {});
    }
  }

  Widget _userField() {
    return InputText.largeTitle(
      controller: controller.userController,
      validator: (value) => controller.validateUser(value),
      title: 'Usuário',
      inputType: TextInputType.text,
      inputAction: TextInputAction.next,
      highlightError: controller.credentialsInvalid,
      onChanged: _onFieldChanged,
    );
  }

  Widget _passwordField() {
    return InputText.largeTitle(
      controller: controller.passwordController,
      validator: (value) => controller.validatePassword(value),
      title: 'Senha',
      inputType: TextInputType.text,
      inputAction: TextInputAction.done,
      obscureText: !controller.showingPassword,
      highlightError: controller.credentialsInvalid,
      onChanged: _onFieldChanged,
      onFieldSubmitted: (_) => _submit(),
      suffixIcon: InkWell(
        onTap: () {
          controller.toggleShowingPassword();
          setState(() {});
        },
        child: Icon(controller.showingPassword ? Icons.visibility_off : Icons.visibility),
      ),
    );
  }

  Widget _loginFields() {
    return ShakeWidget(
      controller: shakeController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _userField(),
          _passwordField(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    if (kIsWeb && size.width >= DesktopMetrics.breakpoint) {
      return _desktopLogin(context);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            width: size.width,
            height: size.height - 30,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Form(
                key: controller.formKey,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        onPressed: () => Navigator.pushNamed(context, '/settings'),
                        icon: Icon(
                          Icons.settings,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 60,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            AppImages.appIconLight,
                            height: 92,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 152,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'BIS',
                            style: TextStyles.titleLogin,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: (size.height * 0.20),
                      left: 0,
                      right: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _loginFields(),
                          _rememberMeCheckbox(),
                          Center(
                            child: ElevatedButton(
                              onPressed: _submit,
                              child: Text('Entrar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.caribbeanGreen,
                                textStyle: TextStyles.buttonBackgroundLarge,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                padding: EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: size.width * 0.3,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            alignment: Alignment.center,
                            child: TextButton(
                              onPressed: () => controller.recoveryPassword(context),
                              child: const Text(
                                'Esqueceu sua senha?',
                                style: TextStyle(fontSize: 14, color: Color(0xFF767775)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                        bottom: 70,
                        child: FutureBuilder<PackageInfo>(
                            future: controller.loadPackageInfo(),
                            builder: (_, snapshot) {
                              if (snapshot.connectionState == ConnectionState.done) {
                                return Column(
                                  children: [
                                    Text(
                                      'versão: ${snapshot.data!.version}',
                                      style: GoogleFonts.montserrat(
                                        color: AppColors.heading,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w300,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                    Text(
                                      'compilação: ${snapshot.data!.buildNumber}',
                                      style: GoogleFonts.montserrat(
                                        color: AppColors.heading,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w300,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                );
                              } else {
                                return isIOS ? CupertinoActivityIndicator(radius: 16) : CircularProgressIndicator();
                              }
                            }))
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rememberMeCheckbox() {
    return CheckboxListTile(
      value: controller.rememberMe,
      onChanged: (value) {
        controller.toggleRememberMe(value);
        setState(() {});
      },
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
      activeColor: AppColors.caribbeanGreen,
      title: Text(
        'Manter conectado neste dispositivo',
        style: TextStyles.listContent,
      ),
    );
  }

  Widget _desktopLogin(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          Expanded(
            child: ColoredBox(
              color: AppColors.paoloVeroneseGreen,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(AppImages.appIconSplash, height: 112),
                  const SizedBox(height: 12),
                  Text(
                    'BIS',
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 10,
                    ),
                  ),
                  Text(
                    'SISTEMAS',
                    style: GoogleFonts.montserrat(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Gestão comercial para representantes',
                    style: GoogleFonts.lexendDeca(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 16,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Entrar',
                              style: GoogleFonts.lexendDeca(
                                fontSize: 32,
                                fontWeight: FontWeight.w500,
                                color: AppColors.heading,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Use o usuário e a senha do representante.',
                              style: TextStyles.listContent,
                            ),
                            const SizedBox(height: 28),
                            _loginFields(),
                            _rememberMeCheckbox(),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _submit,
                              child: const Text('Entrar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.caribbeanGreen,
                                foregroundColor: Colors.white,
                                textStyle: TextStyles.buttonBackground,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                            Align(
                              alignment: Alignment.center,
                              child: TextButton(
                                onPressed: () => controller.recoveryPassword(context),
                                child: const Text(
                                  'Esqueceu sua senha?',
                                  style: TextStyle(fontSize: 14, color: Color(0xFF767775)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            FutureBuilder<PackageInfo>(
                              future: controller.loadPackageInfo(),
                              builder: (_, snapshot) {
                                if (snapshot.connectionState != ConnectionState.done || snapshot.data == null) {
                                  return const SizedBox(
                                    height: 36,
                                    child: Center(child: CircularProgressIndicator()),
                                  );
                                }
                                return Text(
                                  'versão ${snapshot.data!.version}  ·  compilação ${snapshot.data!.buildNumber}',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.montserrat(
                                    color: AppColors.heading,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w300,
                                    letterSpacing: 0.4,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton(
                    tooltip: 'Configurações',
                    onPressed: () => Navigator.pushNamed(context, '/settings'),
                    icon: const Icon(Icons.settings, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
