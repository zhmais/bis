import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/product_search/product_search_controller.dart';
import 'package:bis/shared/models/product.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:bis/shared/widgets/product_list_tile/product_list_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProductSearchPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const ProductSearchPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _ProductSearchPageState createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  final controller = ProductSearchController();

  @override
  void initState() {
    controller.init(widget.arguments);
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
    return AppScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarWidget(title: 'Produtos'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: controller.queryController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) async {
                await controller.query();
                setState(() {});
              },
              decoration: InputDecoration(hintText: 'Id, nome ou cód. barras'),
            ),
          ),
          const SizedBox(height: DesktopMetrics.floatingLabelGap),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await controller.searchBrand(context);
                          setState(() {});
                        },
                        child: TextField(
                          controller: controller.brandController,
                          enabled: false,
                          decoration: InputDecoration(
                            labelText: 'Marca',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => controller.clearBrand(),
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
                          await controller.searchFamily(context);
                          setState(() {});
                        },
                        child: TextField(
                          controller: controller.familyController,
                          enabled: false,
                          decoration: InputDecoration(
                            labelText: 'Família',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => controller.clearFamily(),
                        icon: AppIcons.clearSearch,
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          StreamBuilder<List<Product>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Expanded(
                    child: snapshot.data?.isNotEmpty ?? false
                        ? ListView.separated(
                            itemCount: snapshot.data?.length ?? 0,
                            separatorBuilder: (_, __) => Divider(),
                            itemBuilder: (context, index) {
                              final e = snapshot.data?[index] as Product;
                              return ProductListTile(
                                product: e,
                                paymentTermDiscount: widget.arguments['paymentTermDiscount'],
                                onTap: () => controller.select(context, e),
                                onLongPress: () => Navigator.pushNamed(context, '/product_photo', arguments: e.urlImage1),
                              );
                            },
                          )
                        : Center(
                            child: Text(
                              'Nenhum produto encontrado',
                              style: TextStyles.emptyListText,
                            ),
                          ),
                  );
                } else {
                  return Expanded(
                    child: Center(
                      child: isIOS ? CupertinoActivityIndicator() : CircularProgressIndicator(),
                    ),
                  );
                }
              })
        ],
      ),
    );
  }
}
