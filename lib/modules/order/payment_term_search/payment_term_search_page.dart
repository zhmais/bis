import 'dart:io';

import 'package:bis/modules/order/payment_term_search/payment_term_search_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PaymentTermSearchPage extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const PaymentTermSearchPage({Key? key, required this.arguments})
      : super(key: key);

  @override
  _PaymentTermSearchPageState createState() => _PaymentTermSearchPageState();
}

class _PaymentTermSearchPageState extends State<PaymentTermSearchPage> {
  late PaymentTermSearchController controller;

  @override
  void initState() {
    super.initState();
    controller = PaymentTermSearchController(widget.arguments);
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
            'Condição de Pagamento',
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
                      child: controller.paymentTerms.isNotEmpty
                          ? ListView(
                              children: controller.paymentTerms
                                  .map((e) => InkWell(
                                        child: ListTile(
                                          title: Text(e.name),
                                          subtitle: Text(
                                              'Prazo médio: ${e.mediumTerm} dias'),
                                        ),
                                        onTap: () =>
                                            controller.select(context, e),
                                      ))
                                  .toList(),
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
