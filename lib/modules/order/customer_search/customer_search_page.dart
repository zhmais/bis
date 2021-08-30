import 'dart:io';

import 'package:bis/modules/order/customer_search/customer_search_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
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
                  await controller.search();
                  setState(() {});
                },
                style: TextStyles.input,
                decoration: InputDecoration(
                  hintText: 'Buscar...',
                  suffixIcon: InkWell(
                    child: Icon(Icons.close),
                    onTap: () async {
                      controller.queryController.text = '';
                      await controller.search();
                      FocusScope.of(context).unfocus();
                      setState(() {});
                    },
                  ),
                ),
              ),
            ),
            FutureBuilder(
                future: controller.search(),
                builder: (_, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    return Expanded(
                      child: controller.customers.isNotEmpty
                          ? ListView(
                              children: controller.customers
                                  .map((e) => InkWell(
                                        child: ListTile(
                                          title: Text(e.fantasyName),
                                          subtitle: Text(e.document),
                                        ),
                                        onTap: () =>
                                            controller.select(context, e),
                                      ))
                                  .toList(),
                            )
                          : Center(
                              child: Text(
                                'Nenhum cliente encontrado',
                                style: TextStyles.emptyListText,
                              ),
                            ),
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
