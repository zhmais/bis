import 'dart:io';

import 'package:bis/modules/order/customer_search/customer_search_controller.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/customer_list_tile/customer_list_tile.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/dropdown_search/dropdown_search_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomerSearchPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const CustomerSearchPage({Key? key, required this.arguments})
      : super(key: key);

  @override
  _CustomerSearchPageState createState() => _CustomerSearchPageState();
}

class _CustomerSearchPageState extends State<CustomerSearchPage> {
  late CustomerSearchController controller;

  @override
  void initState() {
    super.initState();
    controller = CustomerSearchController(widget.arguments);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.heading),
          title: Text(
            'Cliente',
            style: TextStyles.inputTitleLarge,
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: controller.queryController,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) async {
                  await controller.query();
                  setState(() {});
                },
                decoration: InputDecoration(
                  hintText: 'Id, razão social ou nome fantasia',
                  // suffixIcon: InkWell(
                  //   child: Icon(Icons.close),
                  //   onTap: () async {
                  //     controller.queryController.text = '';
                  //     await controller.query();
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
                                  separatorBuilder: (_, __) =>
                                      HorizontalDivider(),
                                  itemBuilder: (_, index) {
                                    final e = controller.customers[index];
                                    return CustomerListTile(
                                      customer: e,
                                      onTap: () =>
                                          controller.select(context, e),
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
                            ? CupertinoActivityIndicator()
                            : CircularProgressIndicator(),
                      ),
                    );
                  }
                })
          ],
        ),
      ),
    );
  }
}
