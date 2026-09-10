import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/apis/app/methods/get_analitics.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_icons.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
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

  static SfCartesianChart createChart(double quant, double quantComparative, double result, double resultComparative) {
    //double quantPercent = quant > 0 ? quantComparative / quant * 100 : 100;
    //double resultPercent = result > 0 ? resultComparative / result * 100 : 100;

    List<_SalesData> data = [
      _SalesData('Atual', result, quant, Colors.blue),
      _SalesData('Comparativo', resultComparative, quantComparative, Colors.red),  
    ];

    //Initialize the chart widget
    return SfCartesianChart(
      primaryXAxis: CategoryAxis(),
      // Chart title
      title: ChartTitle(text: 'Vendas'),
      tooltipBehavior: TooltipBehavior(enable: true),
      enableSideBySideSeriesPlacement: false,
      series: <CartesianSeries<_SalesData, String>>[
        ColumnSeries<_SalesData, String>(
          dataSource: data,
          xValueMapper: (_SalesData sales, _) => sales.legend,
          yValueMapper: (_SalesData sales, _) => sales.value,
          pointColorMapper: (_SalesData sales, _) => sales.color,
          name: 'Vendas',
          // Enable data label
          dataLabelSettings: DataLabelSettings(isVisible: true),
        ),
        
        ColumnSeries<_SalesData, String>(
          dataSource: data,
          xValueMapper: (_SalesData sales, _) => sales.legend,
          yValueMapper: (_SalesData sales, _) => sales.compartive,
          name: 'Vendas',
          // Enable data label
          dataLabelSettings: DataLabelSettings(isVisible: true),
        ),
    ],);
  }
  
  
  @override
  Widget build(BuildContext context) {
    

    return Scaffold(
      appBar: AppBarWidget(title: 'Análises'),
      body: Column(
        children: [
          Container(
            color: AppMaterialColors.paoloVeroneseGreen[50],
            child: Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 4),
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
                        createChart(controller.quant, controller.quantComparative, controller.total, controller.totalComparative),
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
