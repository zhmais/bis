import 'dart:io';

import 'package:bis/modules/order/unit_search/unit_search_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class UnitSearchPage extends StatefulWidget {
  const UnitSearchPage({Key? key}) : super(key: key);

  @override
  _UnitSearchPageState createState() => _UnitSearchPageState();
}

class _UnitSearchPageState extends State<UnitSearchPage> {
  final controller = UnitSearchController();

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
            'Unidade',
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
                    child: controller.units.isNotEmpty
                        ? ListView(
                            children: controller.units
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
                              'Nenhuma unidade encontrada',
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
