import 'dart:io';

import 'package:bis/modules/customer/customers_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({Key? key}) : super(key: key);

  @override
  _CustomersPageState createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final controller = CustomersController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Clientes'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/customer_register'),
        child: Icon(Icons.add),
      ),
      body: FutureBuilder(
        future: controller.build(),
        builder: (_, snapshot) {
          if (snapshot.hasData) {
            return ListView(
                children: controller.customers
                    .map((e) => ListTile(
                          title: Text(e.fantasyName),
                          subtitle: Text(e.socialName),
                        ))
                    .toList());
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
