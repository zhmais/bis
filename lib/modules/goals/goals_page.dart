import 'package:bis/shared/utils/platform_info.dart';
import 'package:bis/apis/app/methods/get_goals.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:bis/shared/widgets/goals_list_tile/goals_list_tile.dart';
import 'package:bis/shared/widgets/sort_option_bar/sort_option_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'goals_controller.dart';

class GoalsPage extends StatefulWidget {
  const GoalsPage({Key? key}) : super(key: key);

  @override
  _GoalsPageState createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  final controller = GoalsController();

  @override
  void initState() {
    controller.init();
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
      appBar: AppBarWidget(title: 'Metas'),
      body: Column(
        children: [
          Container(
            color: AppMaterialColors.paoloVeroneseGreen[50],
            child: Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: () => controller.searchRepresentantive(context),
                              child: TextField(
                                controller: controller.representativeController,
                                style: TextStyles.listContentLarge,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Representante',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => controller.clearRepresentative(),
                              icon: AppIcons.clearSearch,
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesktopMetrics.floatingLabelGap),
                  Row(
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: () => controller.setInitialDate(context),
                              child: TextField(
                                controller: controller.initDateController,
                                style: TextStyles.input,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Data Inicial',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => controller.clearInitialDate(),
                              icon: AppIcons.clearSearch,
                            )
                          ],
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: () => controller.setFinalDate(context),
                              child: TextField(
                                controller: controller.finalDateController,
                                style: TextStyles.input,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Data Final',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => controller.clearFinalDate(),
                              icon: AppIcons.clearSearch,
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
            child: SortOptionBar<GoalsSortOption>(
              currentLabel: controller.sortOption.label,
              options: GoalsSortOption.values,
              labelOf: (option) => option.label,
              isSelected: (option) => option == controller.sortOption,
              onSelected: (option) {
                controller.setSortOption(option);
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<GoalsResponse>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  if (snapshot.data?.isNotEmpty == true) {
                    return Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            itemCount: snapshot.data?.length ?? 0,
                            separatorBuilder: (_, __) => HorizontalDivider(color: Colors.grey[200], height: 20),
                            itemBuilder: (context, index) {
                              final e = snapshot.data?[index];
                              return GoalsListTile(
                                order: e!,
                                onTap: () {},
                              );
                            },
                          ),
                        ),
                        Container(
                          color: AppMaterialColors.paoloVeroneseGreen[50],
                          padding: EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Resultados', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                  Text('${controller.results}', style: TextStyles.inputTitle),
                                ],
                              ),
                              Expanded(
                                child: Center(
                                  heightFactor: 0,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('Total Previsto', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                      Text(Utils.currencyFormatTwoDigit(controller.totalGross), style: TextStyles.inputTitle),
                                    ],
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Total Realizado', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                  Text(Utils.currencyFormatTwoDigit(controller.total), style: TextStyles.inputTitle),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Center(child: Text('Nenhuma meta de venda encontrada', style: TextStyles.emptyListText));
                  }
                } else {
                  return Center(child: isIOS ? CupertinoActivityIndicator(radius: 22) : CircularProgressIndicator());
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
