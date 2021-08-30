import 'dart:io';

import 'package:bis/modules/order/product_search/product_search_controller.dart';
import 'package:bis/shared/models/product_brand.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/dropdown_search/dropdown_search_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProductSearchPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const ProductSearchPage({Key? key, required this.arguments})
      : super(key: key);

  @override
  _ProductSearchPageState createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  late ProductSearchController controller;

  @override
  void initState() {
    controller = ProductSearchController(widget.arguments);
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
            'Produto',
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
            Row(
              children: [
                Expanded(
                  child: DropdownSearchWidget(
                      items: controller.brands,
                      selectedItem: controller.brand,
                      title: 'Município',
                      popupTitle: 'Município',
                      hint: 'Marca',
                      // enabled: controller.canEdit,
                      itemAsString: (ProductBrand? e) => e?.name ?? '',
                      validator: (ProductBrand? value) => null,
                      onChanged: (ProductBrand? value) =>
                          controller.brand = value),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: DropdownSearchWidget(
                      items: controller.brands,
                      selectedItem: controller.brand,
                      title: 'Município',
                      popupTitle: 'Município',
                      hint: 'Família',
                      // enabled: controller.canEdit,
                      itemAsString: (ProductBrand? e) => e?.name ?? '',
                      validator: (ProductBrand? value) => null,
                      onChanged: (ProductBrand? value) =>
                          controller.brand = value),
                ),
              ],
            ),
            FutureBuilder(
                future: controller.search(),
                builder: (_, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    return Expanded(
                      child: controller.products.isNotEmpty
                          ? ListView(
                              children: controller.products
                                  .map((e) => InkWell(
                                        child: ListTile(
                                          title: Text(e.name),
                                        ),
                                        onTap: () =>
                                            controller.select(context, e),
                                      ))
                                  .toList(),
                            )
                          : Center(
                              child: Text(
                                'Nenhuma produto encontrado',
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
