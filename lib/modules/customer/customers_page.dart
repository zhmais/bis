import 'dart:io';

import 'package:bis/modules/customer/customers_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({Key? key}) : super(key: key);

  @override
  _CustomersPageState createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final controller = CustomersController();

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor: AppColors.bottleGreen));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Clientes'),
      ),
      body: FutureBuilder(
        future: controller.build(),
        builder: (_, snapshot) {
          if (snapshot.hasData) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
                  child: TextField(
                    controller: controller.searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) {
                      controller.filterCustomers(value);
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'Pesquisar pelo nome',
                      suffixIcon: InkWell(
                        child: Icon(Icons.close),
                        onTap: () {
                          controller.clearSearch();
                          FocusScope.of(context).unfocus();
                          setState(() {});
                        },
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                      children: controller.filteredCustomers
                          .map((e) => ListTile(
                                title: Text(e.fantasyName),
                                subtitle: Text(e.socialName),
                                onTap: () async {
                                  await controller.openEditCustomerRegister(
                                      context, e);
                                  setState(() {});
                                },
                              ))
                          .toList()),
                ),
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
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.caribbeanGreen,
        onPressed: () => controller.openNewCustomerRegister(context),
        child: Icon(Icons.add),
      ),
    );
  }
}
