import 'dart:io';

import 'package:bis/shared/bloc/cities_bloc.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CitySearchPage extends StatefulWidget {
  final String? uf;
  const CitySearchPage({Key? key, this.uf}) : super(key: key);

  @override
  _CitySearchPageState createState() => _CitySearchPageState();
}

class _CitySearchPageState extends State<CitySearchPage> {
  final citiesBloc = CitiesBloc();
  final queryController = TextEditingController();

  @override
  void initState() {
    citiesBloc.query(uf: widget.uf);
    super.initState();
  }

  @override
  void dispose() {
    citiesBloc.closeStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cidade'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Stack(alignment: Alignment.bottomRight, children: [
              TextField(
                controller: queryController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(hintText: 'Nome'),
                onSubmitted: (value) =>
                    citiesBloc.query(uf: widget.uf, query: value),
              ),
              IconButton(
                onPressed: () {
                  queryController.text = '';
                  citiesBloc.query(uf: widget.uf);
                },
                icon: AppIcons.clearSearch,
              )
            ]),
          ),
          Expanded(
            child: StreamBuilder<List<City>?>(
              stream: citiesBloc.stream,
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
                            'Nenhuma cidade encontrado',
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
