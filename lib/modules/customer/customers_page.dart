import 'dart:io';

import 'package:bis/modules/customer/customers_controller.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_symbols.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/customer_list_tile/customer_list_tile.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/dropdown_search/dropdown_search_widget.dart';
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
            child: TextField(
              controller: controller.queryController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) async {
                await controller.query();
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Id, razão social ou nome fantasia',
                // TODO: bug sempre recarregar lista depois de limpar texto
                // suffixIcon: InkWell(
                //   child: Icon(Icons.close),
                //   onTap: () async {
                //     await controller.clearSearch();
                //     FocusScope.of(context).unfocus();
                //     setState(() {});
                //   },
                // ),
              ),
            ),
          ),
          FutureBuilder(
            future: controller.init(),
            builder: (_, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return Expanded(
                  child: Column(children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(children: [
                        Expanded(
                          child: DropdownSearchWidget(
                            items: controller.estates,
                            selectedItem: controller.estate,
                            label: 'UF',
                            itemAsString: (Estate? e) => e?.name ?? '',
                            onChanged: (Estate? value) async {
                              await controller.estateSelected(value!);
                              setState(() {});
                            },
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: DropdownSearchWidget(
                            items: controller.cities,
                            selectedItem: controller.city,
                            label: 'Município',
                            itemAsString: (City? e) => e?.name ?? '',
                            onChanged: (City? value) async {
                              await controller.citySelected(value!);
                              setState(() {});
                            },
                          ),
                        ),
                      ]),
                    ),
                    Expanded(
                      child: controller.customers.isNotEmpty
                          ? ListView.separated(
                              itemCount: controller.customers.length,
                              separatorBuilder: (_, __) => HorizontalDivider(),
                              itemBuilder: (_, index) {
                                final e = controller.customers[index];
                                return CustomerListTile(
                                  customer: e,
                                  onTap: () async {
                                    await controller.openEditCustomerRegister(
                                        context, e);
                                    setState(() {});
                                  },
                                );
                              },
                            )
                          : Center(
                              child: Text(
                                'Nenhum cliente encontrado',
                                style: TextStyles.emptyListText,
                              ),
                            ),
                    )
                  ]),
                );
              } else {
                return Expanded(
                  child: Center(
                    child: Platform.isIOS
                        ? CupertinoActivityIndicator(radius: 22)
                        : CircularProgressIndicator(),
                  ),
                );
              }
            },
          )
        ],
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
