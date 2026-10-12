import 'package:bis/shared/utils/platform_info.dart';
import 'package:bis/modules/representative_search/representative_search_controller.dart';
import 'package:bis/shared/models/representatives.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/representative_list_tile/representative_list_tile.dart';

class RepresentativeSearchPage extends StatefulWidget {
  const RepresentativeSearchPage({Key? key}) : super(key: key);

  @override
  _RepresentativeSearchPageState createState() => _RepresentativeSearchPageState();
}

class _RepresentativeSearchPageState extends State<RepresentativeSearchPage> {
  final controller = RepresentativeSearchController();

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
      appBar: AppBarWidget(title: 'Representantes'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Stack(alignment: Alignment.bottomRight, children: [
              TextField(
                controller: controller.queryController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(hintText: 'Id ou nome'),
                onSubmitted: (value) => controller.query(query: value),
              ),
              IconButton(
                onPressed: () => controller.clearSearch(),
                icon: AppIcons.clearSearch,
              )
            ]),
          ),
          Expanded(
            child: StreamBuilder<List<Representatives>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data?.isNotEmpty ?? true
                      ? ListView.separated(
                          itemCount: snapshot.data?.length ?? 0,
                          separatorBuilder: (_, __) => Divider(),
                          itemBuilder: (context, index) {
                            final e = snapshot.data?[index] as Representatives;
                            return RepresentativeListTile(
                              representative: e,
                              onTap: () => Navigator.pop(context, e),
                            );
                          })
                      : Center(
                          child: Text(
                            'Nenhum representante encontrado',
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
