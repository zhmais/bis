import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/product_brand_search/product_brand_search_controller.dart';
import 'package:bis/modules/product_brand_search/product_brand_search_arguments.dart';
import 'package:bis/shared/models/product_brand.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';

class ProductBrandSearchPage extends StatefulWidget {
  final ProductBrandSearchArguments arguments;
  const ProductBrandSearchPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _ProductBrandSearchPageState createState() => _ProductBrandSearchPageState();
}

class _ProductBrandSearchPageState extends State<ProductBrandSearchPage> {
  late ProductBrandSearchController controller;

  @override
  void initState() {
    controller = ProductBrandSearchController(widget.arguments.companyUnitId);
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
      appBar: AppBarWidget(title: 'Marcas'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Stack(alignment: Alignment.bottomRight, children: [
              TextField(
                controller: controller.queryController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(hintText: 'Id ou nome'),
                onSubmitted: (value) => controller.query(query: value),
              ),
              IconButton(
                onPressed: () => controller.clearSearch(),
                icon: AppIcons.clearSearch,
              )
            ]),
          ),
          Expanded(
            child: StreamBuilder<List<ProductBrand>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? ListView.separated(
                          itemCount: snapshot.data?.length ?? 0,
                          separatorBuilder: (_, __) => Divider(),
                          itemBuilder: (context, index) {
                            final e = snapshot.data?[index];
                            return ListTile(
                              title: Text(
                                e?.name != null ? '${e?.productBrandId} - ${e?.name}' : '',
                                style: TextStyles.listTitle,
                              ),
                              onTap: () => Navigator.pop(context, e),
                            );
                          })
                      : Center(
                          child: Text(
                            'Nenhuma marca encontrada',
                            style: TextStyles.emptyListText,
                          ),
                        );
                } else {
                  return Center(
                    child: isIOS ? CupertinoActivityIndicator(radius: 22) : CircularProgressIndicator(),
                  );
                }
              },
            ),
          )
        ],
      ),
    );
  }
}
