import 'package:bis/modules/login/login_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_images.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/input_text/input_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final controller = LoginController();

  @override
  Widget build(BuildContext context) {
    // SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    // SystemChrome.setSystemUIOverlayStyle(
    //     SystemUiOverlayStyle(statusBarColor: AppColors.bottleGreen));
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            child: Container(
              width: size.width,
              height: size.height,
              child: Form(
                key: controller.formKey,
                child: Stack(
                  children: [
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/settings'),
                        icon: Icon(
                          Icons.settings,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 84,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            AppImages.appIconLight,
                            height: 92,
                          ),
                          Text(
                            'BIS',
                            style: TextStyles.titleLogin,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: (size.height * 0.25),
                      left: 0,
                      right: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InputText.largeTitle(
                            controller: controller.userController,
                            validator: (value) =>
                                controller.validateUser(value),
                            title: 'Usuário',
                            inputType: TextInputType.text,
                            inputAction: TextInputAction.next,
                          ),
                          InputText.largeTitle(
                            controller: controller.passwordController,
                            validator: (value) =>
                                controller.validatePassword(value),
                            title: 'Senha',
                            inputType: TextInputType.text,
                            inputAction: TextInputAction.done,
                            obscureText: !controller.showingPassword,
                            suffixIcon: InkWell(
                              onTap: () {
                                controller.toggleShowingPassword();
                                setState(() {});
                              },
                              child: Icon(controller.showingPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility),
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
                                primary: AppColors.caribbeanGreen,
                                textStyle: TextStyles.buttonBackgroundLarge,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4)),
                                padding: EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: size.width * 0.3,
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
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
