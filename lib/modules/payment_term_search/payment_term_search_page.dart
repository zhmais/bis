import 'dart:io';

import 'package:bis/modules/payment_term_search/payment_term_search_arguments.dart';
import 'package:bis/modules/payment_term_search/payment_term_search_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/payment_term_list_tile/payment_term_list_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class PaymentTermSearchPage extends StatefulWidget {
  final PaymentTermSearchArguments arguments;
  const PaymentTermSearchPage({Key? key, required this.arguments}) : super(key: key);

  @override
  _PaymentTermSearchPageState createState() => _PaymentTermSearchPageState();
}

class _PaymentTermSearchPageState extends State<PaymentTermSearchPage> {
  late PaymentTermSearchController controller;
  late PaymentTermSearchArguments arguments;

  @override
  void initState() {
    arguments = widget.arguments;
    controller = PaymentTermSearchController(widget.arguments);
    controller.init(context, arguments);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBarWidget(title: 'Condições de Pagamento'),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: controller.queryController,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) async {
                  await controller.query(widget.arguments.companyUnit!.id);
                  setState(() {});
                },
                decoration: InputDecoration(hintText: 'Id ou nome'),
              ),
            ),
            FutureBuilder(
                future: controller.query(widget.arguments.companyUnit!.id),
                builder: (_, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done) {
                    return Expanded(
                      child: controller.paymentTerms.isNotEmpty
                          ? ListView.separated(
                              itemCount: controller.paymentTerms.length,
                              separatorBuilder: (_, __) => Divider(),
                              itemBuilder: (_, index) {
                                final e = controller.paymentTerms[index];
                                return PaymentTermListTile(
                                    paymentTerm: e,
                                    onTap: () => controller.select(
                                          context,
                                          e,
                                          route: widget.arguments.onSelectPushToRoute,
                                          companyUnit: widget.arguments.companyUnit,
                                          customer: widget.arguments.customer,
                                          priceList: widget.arguments.priceList,
                                          orderType: widget.arguments.orderType,
                                          items: widget.arguments.items,
                                        ));
                              },
                            )
                          : Center(
                              child: Text(
                                'Nenhuma condição de pagamento encontrada',
                                style: TextStyles.emptyListText,
                              ),
                            ),
                    );
                  } else {
                    return Expanded(
                      child: Center(
                        child: Platform.isIOS ? CupertinoActivityIndicator() : CircularProgressIndicator(),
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
