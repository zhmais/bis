import 'dart:io';

import 'package:bis/modules/company_unit_search/company_unit_search_arguments.dart';
import 'package:bis/modules/company_unit_search/company_unit_search_controller.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/company_unit_list_tile/company_unit_list_tile.dart';
import 'package:bis/shared/widgets/divider/list_divider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CompanyUnitSearchPage extends StatefulWidget {
  final CompanyUnitSearchArguments? arguments;
  const CompanyUnitSearchPage({
    Key? key,
    this.arguments,
  }) : super(key: key);

  @override
  _CompanyUnitSearchPageState createState() => _CompanyUnitSearchPageState();
}

class _CompanyUnitSearchPageState extends State<CompanyUnitSearchPage> {
  final controller = CompanyUnitSearchController();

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
      appBar: AppBarWidget(title: 'Unidades'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Stack(alignment: Alignment.bottomRight, children: [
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
          ),
          Expanded(
            child: StreamBuilder<List<CompanyUnit>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? ListView.separated(
                          itemCount: snapshot.data?.length ?? 0,
                          separatorBuilder: (_, __) => ListSeparator(),
                          itemBuilder: (context, index) {
                            final e = snapshot.data?[index] as CompanyUnit;
                            return CompanyUnitListTile(
                              companyUnit: e,
                              onTap: () => controller.select(context, e,
                                  route: widget.arguments?.onSelectPushToRoute),
                            );
                          })
                      : Center(
                          child: Text(
                            'Nenhuma unidade encontrada',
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
    );
  }
}
