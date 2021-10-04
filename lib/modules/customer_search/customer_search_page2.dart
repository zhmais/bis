import 'dart:io';

import 'package:bis/modules/customer_search/customer_search2_controller.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/customer_list_tile/customer_list_tile.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomerSearchPage2 extends StatefulWidget {
  const CustomerSearchPage2({Key? key}) : super(key: key);

  @override
  _CustomerSearchPage2State createState() => _CustomerSearchPage2State();
}

class _CustomerSearchPage2State extends State<CustomerSearchPage2> {
  final controller = CustomerSearch2Controller();

  @override
  void initState() {
    controller.query();
    super.initState();
  }

  @override
  void dispose() {
    controller.customersBloc.closeStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cliente'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Column(
              children: [
                Stack(alignment: Alignment.bottomRight, children: [
                  TextField(
                    controller: controller.queryController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                        hintText: 'Id, razão social ou nome fantasia'),
                    onSubmitted: (value) async {
                      controller.query();
                      setState(() {});
                    },
                  ),
                  IconButton(
                    onPressed: () => controller.clearSearch(),
                    icon: AppIcons.clearSearch,
                  )
                ]),
                Row(
                  children: [
                    Expanded(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          GestureDetector(
                            onTap: () async {
                              await controller.searchEstate(context);
                              setState(() {});
                            },
                            child: TextField(
                              controller: controller.estateController,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: 'Estado',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => controller.clearEstate(),
                            icon: AppIcons.clearSearch,
                          )
                        ],
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          GestureDetector(
                            onTap: () async {
                              await controller.searchCity(context);
                              setState(() {});
                            },
                            child: TextField(
                              controller: controller.cityController,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: 'Município',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => controller.clearCity(),
                            icon: AppIcons.clearSearch,
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
          Expanded(
              child: StreamBuilder<List<Customer>?>(
            stream: controller.customersBloc.stream,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return snapshot.data?.isNotEmpty ?? true
                    ? ListView.separated(
                        itemCount: snapshot.data?.length ?? 0,
                        separatorBuilder: (_, __) => HorizontalDivider(),
                        itemBuilder: (context, index) {
                          final e = snapshot.data?[index];
                          return CustomerListTile(
                            customer: e!,
                            onTap: () => Navigator.pop(context, e),
                          );
                        },
                      )
                    : Center(
                        child: Text(
                          'Nenhum cliente encontrado para a busca',
                          style: TextStyles.emptyListText,
                        ),
                      );
              } else {
                return Center(
                  child: Platform.isIOS
                      ? CupertinoActivityIndicator(radius: 22)
                      : CircularProgressIndicator(),
                );
              }
            },
          ))
        ],
      ),
    );
  }
}
