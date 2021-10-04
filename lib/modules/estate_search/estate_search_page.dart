import 'dart:io';

import 'package:bis/shared/bloc/estates_block.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class EstateSearchPage extends StatefulWidget {
  const EstateSearchPage({Key? key}) : super(key: key);

  @override
  _EstateSearchPageState createState() => _EstateSearchPageState();
}

class _EstateSearchPageState extends State<EstateSearchPage> {
  final estateBloc = EstatesBloc();
  final queryController = TextEditingController();

  @override
  void initState() {
    estateBloc.query();
    super.initState();
  }

  @override
  void dispose() {
    estateBloc.closeStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Estado'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Stack(alignment: Alignment.bottomRight, children: [
              TextField(
                controller: queryController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(hintText: 'UF ou nome'),
                onSubmitted: (value) => estateBloc.query(query: value),
              ),
              IconButton(
                onPressed: () {
                  queryController.text = '';
                  estateBloc.query();
                },
                icon: AppIcons.clearSearch,
              )
            ]),
          ),
          Expanded(
            child: StreamBuilder<List<Estate>?>(
              stream: estateBloc.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? ListView.separated(
                          itemCount: snapshot.data?.length ?? 0,
                          separatorBuilder: (_, __) => HorizontalDivider(),
                          itemBuilder: (context, index) {
                            final e = snapshot.data?[index];
                            return ListTile(
                              title: Text(e?.name ?? ''),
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
