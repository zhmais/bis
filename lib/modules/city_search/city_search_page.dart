import 'dart:io';

import 'package:bis/modules/city_search/city_search_controller.dart';
import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/city_list_tile/city_list_tile.dart';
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
  final controller = CitySearchController();

  @override
  void initState() {
    controller.query(uf: widget.uf);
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
      appBar: AppBarWidget(title: 'Cidades'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Stack(alignment: Alignment.bottomRight, children: [
              TextField(
                controller: controller.queryController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(hintText: 'Nome'),
                onSubmitted: (value) =>
                    controller.query(uf: widget.uf, query: value),
              ),
              IconButton(
                onPressed: () => controller.clearSearch(widget.uf),
                icon: AppIcons.clearSearch,
              )
            ]),
          ),
          Expanded(
            child: StreamBuilder<List<City>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? ListView.separated(
                          itemCount: snapshot.data?.length ?? 0,
                          separatorBuilder: (_, __) => HorizontalDivider(),
                          itemBuilder: (context, index) {
                            final e = snapshot.data?[index] as City;
                            return CityListTile(
                              city: e,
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
