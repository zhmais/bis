import 'package:bis/apis/app/methods/get_goals.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../settings.dart';

class GoalsListTile extends StatelessWidget {
  final GoalsResponse order;
  final VoidCallback? onTap;
  const GoalsListTile({Key? key, required this.order, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${order.representativeId} - ${order.representativeName}', style: TextStyles.listTitle),
            SizedBox(height: 4),
            Visibility(
              visible: order.percent! >= 90,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          order.percent! >= 90 && order.percent! < 100 ? 'CONCLUINDO' : (order.percent! >= 100 ? 'CONCLUÍDO' : ''),
                          style: order.percent! >= 90 && order.percent! < 100 ? TextStyles.listContentLargeWarning : (order.percent! >= 100 ? TextStyles.listContentLargeSuccess : TextStyles.listLabelBold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.grey[300], height: 10, thickness: 0.5, indent: 30, endIndent: 30),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text('Data', style: TextStyles.listLabelBold),
                      Text(order.date == null ? '' : DateFormat('dd-MM-yyyy').format(order.date!), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text('Percentual', style: TextStyles.listLabelBold),
                      Text('${order.percent}%', style: order.percent! >= 90 && order.percent! < 100 ? TextStyles.listContentLargeWarning : (order.percent! >= 100 ? TextStyles.listContentLargeSuccess : TextStyles.listContentLarge)),
                    ],
                  ),
                ),
              ],
            ),
            Divider(color: Colors.grey[300], height: 10, thickness: 0.5, indent: 30, endIndent: 30),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Qtd. Previsto', style: TextStyles.listLabel),
                      Text('${order.quantForeseen!.toStringAsFixed(Settings.instance.quantityDecimals)}', style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Qtd. Realizado', style: TextStyles.listLabel),
                      Text('${order.quantAccomplished!.toStringAsFixed(Settings.instance.quantityDecimals)}', style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Qtd. Restante', style: TextStyles.listLabel),
                      Text('${order.quantForeseen! - order.quantAccomplished!}', style: order.quantForeseen! > order.quantAccomplished! ? TextStyles.listContentLargeWarning : TextStyles.listContentLargeSuccess),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vlr. Previsto', style: TextStyles.listLabel),
                      Text(Utils.currencyFormatTwoDigit(order.valueForeseen), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vlr. Realizado', style: TextStyles.listLabel),
                      Text(Utils.currencyFormatTwoDigit(order.valueAccomplished), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vlr. Restante', style: TextStyles.listLabel),
                      Text('${Utils.currencyFormatTwoDigit(order.valueForeseen! - order.valueAccomplished!)}', style: order.valueForeseen! > order.valueAccomplished! ? TextStyles.listContentLargeWarning : TextStyles.listContentLargeSuccess),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
