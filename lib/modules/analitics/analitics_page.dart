import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/apis/app/methods/get_analitics.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'analitics_controller.dart';
//import 'package:charts_flutter/flutter.dart' as charts;

class AnaliticsPage extends StatefulWidget {
  const AnaliticsPage({Key? key}) : super(key: key);

  @override
  _AnaliticsPageState createState() => _AnaliticsPageState();
}

class _SalesData {
  _SalesData(this.legend, this.value, this.compartive, this.color);

  final String legend;
  final double value;
  final double compartive;
  final Color color;
}

class _AnaliticsPageState extends State<AnaliticsPage> {
  final controller = AnaliticsController();

  @override
  void initState() {
    controller.init();
    super.initState();    
  }

  @override
  void dispose() {
    super.dispose();
  }

  static SfCartesianChart _barChart(String title, List<_SalesData> data) {
    return SfCartesianChart(
      primaryXAxis: CategoryAxis(),
      title: ChartTitle(text: title),
      tooltipBehavior: TooltipBehavior(enable: true),
      series: <CartesianSeries<_SalesData, String>>[
        ColumnSeries<_SalesData, String>(
          dataSource: data,
          xValueMapper: (_SalesData sales, _) => sales.legend,
          yValueMapper: (_SalesData sales, _) => sales.value,
          pointColorMapper: (_SalesData sales, _) => sales.color,
          name: title,
          dataLabelSettings: const DataLabelSettings(isVisible: true),
        ),
      ],
    );
  }

  Widget _charts(double quant, double quantComparative, double result, double resultComparative) {
    final valueChart = _barChart('Valor', [
      _SalesData('Atual', result, 0, Colors.blue),
      _SalesData('Comparativo', resultComparative, 0, Colors.red),
    ]);
    final qtyChart = _barChart('Positivação', [
      _SalesData('Atual', quant, 0, AppColors.paoloVeroneseGreen),
      _SalesData('Comparativo', quantComparative, 0, Colors.orange),
    ]);
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = DesktopMetrics.useWideLists(context, availableWidth: constraints.maxWidth);
        if (sideBySide) {
          return Row(
            children: [
              Expanded(child: valueChart),
              Expanded(child: qtyChart),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: valueChart),
            Expanded(child: qtyChart),
          ],
        );
      },
    );
  }
  
  
  @override
  Widget build(BuildContext context) {
    

    return AppScaffold(
      appBar: AppBarWidget(title: 'Análises'),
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
                  const SizedBox(height: DesktopMetrics.floatingLabelGap),
                  Row(
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: () => controller.setInitialComparativeDate(context),
                              child: TextField(
                                controller: controller.initDateComparativeController,
                                style: TextStyles.input,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Comparativo Inicial',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => controller.clearInitialComparativeDate(),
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
                              onTap: () => controller.setFinalComparativeDate(context),
                              child: TextField(
                                controller: controller.finalDateComparativeController,
                                style: TextStyles.input,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Comparativo Final',
                                  labelStyle: TextStyles.listLabelBold,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => controller.clearFinalComparativeDate(),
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
          Expanded(
            child: StreamBuilder<List<AnaliticsResponse>?>(
              stream: controller.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  if (snapshot.data?.isNotEmpty == true && (controller.quant > 0 || controller.quantComparative > 0)) {
                    return Column(
                      children: [
                        Expanded(child: _charts(controller.quant, controller.quantComparative, controller.total, controller.totalComparative)),
                        Container(
                          color: AppMaterialColors.paoloVeroneseGreen[50],
                          padding: EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Período', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                    Text('Primário', style: GoogleFonts.lexendDeca(fontSize: 16, color: Colors.blue)),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Total', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                    Text(Utils.currencyFormatTwoDigit(controller.total), style: TextStyles.inputTitle),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Positivação', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                    Text('${controller.quant.toStringAsFixed(Settings.instance.quantityDecimals)}', style: TextStyles.inputTitle),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          color: AppMaterialColors.paoloVeroneseGreen[50],
                          padding: EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Período', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                    Text('Comparativo', style: GoogleFonts.lexendDeca(fontSize: 16, color: Colors.red)),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Total', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                    Text(Utils.currencyFormatTwoDigit(controller.totalComparative), style: TextStyles.inputTitle),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Positivação', style: TextStyle(fontSize: 12, color: AppColors.heading)),
                                    Text('${controller.quantComparative.toStringAsFixed(Settings.instance.quantityDecimals)}', style: TextStyles.inputTitle),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Center(child: Text('Nenhuma análise de vendas encontrada', style: TextStyles.emptyListText));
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
