import 'dart:io';

import 'package:bis/shared/bloc/company_unit_bloc.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CompanyUnitSearchPage extends StatefulWidget {
  const CompanyUnitSearchPage({Key? key}) : super(key: key);

  @override
  _CompanyUnitSearchPageState createState() => _CompanyUnitSearchPageState();
}

class _CompanyUnitSearchPageState extends State<CompanyUnitSearchPage> {
  final companyUnitBloc = CompanyUnitBloc();
  final queryController = TextEditingController();

  @override
  void initState() {
    companyUnitBloc.query();
    super.initState();
  }

  @override
  void dispose() {
    companyUnitBloc.closeStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Unidade'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Stack(alignment: Alignment.bottomRight, children: [
              TextField(
                controller: queryController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                    hintText: 'Id, razão social ou nome fantasia'),
                onSubmitted: (value) => companyUnitBloc.query(query: value),
              ),
              IconButton(
                onPressed: () {
                  queryController.text = '';
                  companyUnitBloc.query();
                },
                icon: AppIcons.clearSearch,
              )
            ]),
          ),
          Expanded(
            child: StreamBuilder<List<CompanyUnit>?>(
              stream: companyUnitBloc.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? ListView.separated(
                          itemCount: snapshot.data?.length ?? 0,
                          separatorBuilder: (_, __) => HorizontalDivider(),
                          itemBuilder: (context, index) {
                            final e = snapshot.data?[index];
                            return ListTile(
                              title: Text(e?.fantasyName ?? ''),
                              onTap: () => Navigator.pop(context, e),
                            );
                          })
                      : Center(
                          child: Text(
                            'Nenhum estado encontrado',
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
