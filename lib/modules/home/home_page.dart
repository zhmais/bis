import 'dart:io';

import 'package:bis/modules/home/home_controller.dart';
import 'package:bis/shared/widgets/card_menu_item/card_menu_item.dart';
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
            return Builder(builder: (context) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CardMenuItem(
                      icon: Icons.people_rounded,
                      text: 'Clientes',
                      onTap: () => Navigator.pushNamed(context, '/customers'),
                    ),
                    CardMenuItem(
                      icon: Icons.list_rounded,
                      text: 'Pedidos',
                      onTap: () => Navigator.pushNamed(context, '/orders'),
                    ),
                    CardMenuItem(
                      icon: Icons.shopping_bag_rounded,
                      text: 'Vendas',
                      onTap: () => Navigator.pushNamed(context, '/orders'),
                    ),
                    CardMenuItem(
                      icon: Icons.attach_money_rounded,
                      text: 'Financeiro',
                      onTap: () => Navigator.pushNamed(context, '/orders'),
                    ),
                    CardMenuItem(
                      icon: Icons.trending_up_rounded,
                      text: 'Metas',
                      onTap: () => Navigator.pushNamed(context, '/orders'),
                    ),
                    CardMenuItem(
                      icon: Icons.analytics_rounded,
                      text: 'Análise',
                      onTap: () => Navigator.pushNamed(context, '/orders'),
                    ),
                  ],
                ),
              );
            });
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
