import 'dart:io';

import 'package:bis/modules/home/home_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = HomeController();

  @override
  Widget build(BuildContext context) {
    // SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

    return Scaffold(
      appBar: AppBar(title: Text('TH+ BIS'), actions: <Widget>[
        PopupMenuButton<String>(
            onSelected: (value) => controller.menuItemSelected(context, value),
            itemBuilder: (context) {
              return {'Sair'}
                  .map((choice) =>
                      PopupMenuItem<String>(child: Text(choice), value: choice))
                  .toList();
            }),
      ]),
      body: FutureBuilder(
        future: controller.updateCache(context),
        builder: (_, snapshot) {
          if (snapshot.hasData) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: () => Navigator.pushNamed(context, '/customers'),
                  child: Container(
                    alignment: Alignment.center,
                    height: 100,
                    color: AppMaterialColors.paoloVeroneseGreen[50],
                    child: Text(
                      'Clientes',
                      style: TextStyles.inputTitleLarge,
                    ),
                  ),
                ),
                SizedBox(height: 33),
                InkWell(
                  onTap: () => Navigator.pushNamed(context, '/orders'),
                  child: Container(
                    alignment: Alignment.center,
                    height: 100,
                    color: AppMaterialColors.paoloVeroneseGreen[50],
                    child: Text(
                      'Pedidos',
                      style: TextStyles.inputTitleLarge,
                    ),
                  ),
                )
              ],
            );
          } else {
            return Container(
              child: Center(
                child: Platform.isIOS
                    ? CupertinoActivityIndicator(radius: 22)
                    : CircularProgressIndicator(),
              ),
            );
          }
        },
      ),
    );
  }
}
