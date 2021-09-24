import 'dart:io';

import 'package:bis/modules/order/price_list_search/price_list_search_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_symbols.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PriceListSearchPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const PriceListSearchPage({Key? key, required this.arguments})
      : super(key: key);

  @override
  _PriceListSearchPageState createState() => _PriceListSearchPageState();
}

class _PriceListSearchPageState extends State<PriceListSearchPage> {
  late PriceListSearchController controller;

  @override
  void initState() {
    controller = PriceListSearchController(widget.arguments);
    super.initState();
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
            'Tabela de Preço',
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
                  hintText: 'Id ou nome',
                  // suffixIcon: InkWell(
                  //   child: Icon(Icons.close),
                  //   onTap: () async {
                  //     controller.queryController.text = '';
                  //     await controller.search();
                  //     FocusScope.of(context).unfocus();
                  //     setState(() {});
                  //   },
                  // ),
                ),
              ),
            ),
            FutureBuilder(
              future: controller.query(),
              builder: (_, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return Expanded(
                    child: controller.priceLists.isNotEmpty
                        ? ListView.separated(
                            itemCount: controller.priceLists.length,
                            separatorBuilder: (_, __) => HorizontalDivider(),
                            itemBuilder: (_, index) {
                              final e = controller.priceLists[index];
                              return ListTile(
                                title: Text(
                                    '${e.priceListId} ${AppSymbols.bullet} ${e.name}'),
                                onTap: () => controller.select(context, e),
                              );
                            })
                        : Center(
                            child: Text(
                              'Nenhuma tabela de preço encontrada',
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
              },
            ),
          ],
        ),
      ),
    );
  }
}
