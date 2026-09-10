import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/login/login_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_images.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/input_text/input_text.dart';
import 'package:flutter/cupertino.dart';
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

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
                          InputText.largeTitle(
                            controller: controller.userController,
                            validator: (value) => controller.validateUser(value),
                            title: 'Usuário',
                            inputType: TextInputType.text,
                            inputAction: TextInputAction.next,
                          ),
                          InputText.largeTitle(
                            controller: controller.passwordController,
                            validator: (value) => controller.validatePassword(value),
                            title: 'Senha',
                            inputType: TextInputType.text,
                            inputAction: TextInputAction.done,
                            obscureText: !controller.showingPassword,
                            suffixIcon: InkWell(
                              onTap: () {
                                controller.toggleShowingPassword();
                                setState(() {});
                              },
                              child: Icon(controller.showingPassword ? Icons.visibility_off : Icons.visibility),
                            ),
                          ),
                          Center(
                            child: ElevatedButton(
                              onPressed: () {
                                controller.login(context);
                                setState(() {});
                              },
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
}
