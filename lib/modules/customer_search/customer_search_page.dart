import 'dart:io';

import 'package:bis/modules/customer_search/customer_search_controller.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/customer_list_tile/customer_list_tile.dart';
import 'package:bis/shared/widgets/divider/list_divider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomerSearchPage extends StatefulWidget {
  final CustomerSearchArguments? arguments;
  const CustomerSearchPage({
    Key? key,
    this.arguments,
  }) : super(key: key);

  @override
  _CustomerSearchPageState createState() => _CustomerSearchPageState();
}

class _CustomerSearchPageState extends State<CustomerSearchPage> {
  final controller = CustomerSearchController();

  @override
  void initState() {
    controller.query();
    super.initState();
  }

  @override
  void dispose() {
    controller.closeStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: 'Clientes'),
      // appBar: AppBar(title: Text('Clientes')),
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
                    onSubmitted: (value) => controller.query(query: value),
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
                                labelText: 'Cidade',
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
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? ListView.separated(
                          itemCount: snapshot.data?.length ?? 0,
                          separatorBuilder: (_, __) => ListSeparator(),
                          itemBuilder: (context, index) {
                            final e = snapshot.data?[index] as Customer;
                            return CustomerListTile(
                                customer: e,
                                onTap: () async => controller.select(
                                      context,
                                      e,
                                      route:
                                          widget.arguments?.onSelectPushToRoute,
                                      companyUnit:
                                          widget.arguments?.companyUnit,
                                    ));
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
            ),
          )
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      floatingActionButton: Visibility(
        visible: widget.arguments?.showAddButton ?? true,
        child: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: FloatingActionButton(
            mini: true,
            backgroundColor: AppColors.middleBlueGreen,
            foregroundColor: AppColors.caribbeanGreen,
            child: Icon(Icons.add_rounded),
            onPressed: () async {
              await Navigator.pushNamed(context, '/customer_register');
              setState(() {});
            },
          ),
        ),
      ),
    );
  }
}
