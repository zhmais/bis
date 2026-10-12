import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/estate_search/estate_search_controller.dart';
import 'package:bis/shared/models/estate.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/estate_list_tile/estate_list_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';

class EstateSearchPage extends StatefulWidget {
  const EstateSearchPage({Key? key}) : super(key: key);

  @override
  _EstateSearchPageState createState() => _EstateSearchPageState();
}

class _EstateSearchPageState extends State<EstateSearchPage> {
  final controller = EstateSearchController();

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
    return AppScaffold(
      appBar: AppBarWidget(title: 'Estados'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                TextField(
                  controller: controller.queryController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(hintText: 'UF ou nome'),
                  onSubmitted: (value) => controller.query(query: value),
                ),
                IconButton(
                  onPressed: () => controller.clearSearch(),
                  icon: AppIcons.clearSearch,
                )
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Estate>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? ListView.separated(
                          itemCount: snapshot.data?.length ?? 0,
                          separatorBuilder: (_, __) => Divider(),
                          itemBuilder: (context, index) {
                            final e = snapshot.data?[index] as Estate;
                            return EstateListTile(
                              estate: e,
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
