import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/price_list_search/price_list_search_arguments.dart';
import 'package:bis/modules/price_list_search/price_list_search_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/price_list_list_tile/price_list_list_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';

class PriceListSearchPage extends StatefulWidget {
  final PriceListSearchArguments arguments;
  const PriceListSearchPage({
    Key? key,
    required this.arguments,
  }) : super(key: key);

  @override
  _PriceListSearchPageState createState() => _PriceListSearchPageState();
}

class _PriceListSearchPageState extends State<PriceListSearchPage> {
  late PriceListSearchController controller;
  late PriceListSearchArguments arguments;

  @override
  void initState() {
    arguments = widget.arguments;
    controller = PriceListSearchController(arguments);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBarWidget(title: 'Tabelas de Preço'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: controller.queryController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) async {
                await controller.query(arguments.companyUnit!.id);
                setState(() {});
              },
              decoration: InputDecoration(hintText: 'Id ou nome'),
            ),
          ),
          FutureBuilder(
            future: controller.query(arguments.companyUnit!.id),
            builder: (_, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return Expanded(
                  child: controller.priceLists.isNotEmpty
                      ? ListView.separated(
                          itemCount: controller.priceLists.length,
                          separatorBuilder: (_, __) => Divider(),
                          itemBuilder: (_, index) {
                            final e = controller.priceLists[index];
                            return PriceListListTile(
                              priceList: e,
                              onTap: () => controller.select(
                                context,
                                e,
                                route: widget.arguments.onSelectPushToRoute,
                                companyUnit: widget.arguments.companyUnit,
                                customer: widget.arguments.customer,
                                orderType: widget.arguments.orderType,
                                items: widget.arguments.items,
                              ),
                            );
                          },
                        )
                      : Center(
                          child: Text('Nenhuma tabela de preço encontrada',
                              style: TextStyles.emptyListText),
                        ),
                );
              } else {
                return Expanded(
                    child: Center(
                        child: isIOS
                            ? CupertinoActivityIndicator()
                            : CircularProgressIndicator()));
              }
            },
          ),
        ],
      ),
    );
  }
}
