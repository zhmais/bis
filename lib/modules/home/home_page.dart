import 'package:bis/modules/home/home_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text('TH+ BIS'), actions: <Widget>[
        PopupMenuButton<String>(
            onSelected: (value) => controller.menuItemSelected(value),
            itemBuilder: (context) {
              return {'Limpar Banco de Dados'}
                  .map((choice) =>
                      PopupMenuItem<String>(child: Text(choice), value: choice))
                  .toList();
            }),
      ]),
      body: Column(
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
          )
        ],
      ),
    );
  }
}
