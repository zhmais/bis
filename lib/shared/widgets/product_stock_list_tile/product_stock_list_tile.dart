import 'package:bis/shared/models/product_stock.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_symbols.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProductStockListTile extends StatelessWidget {
  final ProductStock stock;
  const ProductStockListTile({Key? key, required this.stock}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var inputFormat = DateFormat('yyyy-MM-dd');
    var date1 = inputFormat.parse(stock.batchDate);

    var outputFormat = DateFormat('dd/MM/yyyy');
    var date2 = outputFormat.format(date1);

    return Column(
      children: [
        _listTile(date2),
      ],
    );
  }

  Widget _listTile(var date) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lote', style: TextStyles.listLabel),
                    Text(stock.productBatch, style: TextStyles.listContent),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('Vencto', style: TextStyles.listLabel), Text(date, style: TextStyles.listContent)],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('Estoque', style: TextStyles.listLabel), Text(Utils.decimalFormat(stock.stock, decimals: Settings.instance.quantityDecimals), style: TextStyles.listContent)],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
