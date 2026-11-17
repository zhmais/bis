import 'package:bis/apis/app/methods/get_goals.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../settings.dart';

class GoalsListTile extends StatelessWidget {
  final GoalsResponse order;
  final VoidCallback? onTap;
  const GoalsListTile({Key? key, required this.order, this.onTap}) : super(key: key);

  Widget _metric(String label, String value, {TextStyle? valueStyle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyles.listLabel),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: valueStyle ?? TextStyles.listContentLarge),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = DesktopMetrics.useWideLists(context, availableWidth: constraints.maxWidth);
        if (wide) return _wideTile();
        return _compactTile();
      },
    );
  }

  Widget _wideTile() {
      final percent = order.percent ?? 0;
      final percentStyle = percent >= 100
          ? TextStyles.listContentLargeSuccess
          : (percent >= 90 ? TextStyles.listContentLargeWarning : TextStyles.listContentLarge);
      final status = percent >= 100 ? 'Concluído' : (percent >= 90 ? 'Concluindo' : '');
      final qtyRest = order.quantForeseen! - order.quantAccomplished!;
      final valueRest = order.valueForeseen! - order.valueAccomplished!;
      return InkWell(
        onTap: onTap,
        hoverColor: AppColors.middleBlueGreen.withValues(alpha: 0.28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${order.representativeId} - ${order.representativeName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.listTitle,
                    ),
                  ),
                  Text(status, style: percentStyle),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _metric('Data', order.date == null ? '' : DateFormat('dd/MM/yyyy').format(order.date!))),
                  Expanded(child: _metric('Percentual', '$percent%', valueStyle: percentStyle)),
                  Expanded(child: _metric('Qtd. previsto', order.quantForeseen!.toStringAsFixed(Settings.instance.quantityDecimals))),
                  Expanded(child: _metric('Qtd. realizado', order.quantAccomplished!.toStringAsFixed(Settings.instance.quantityDecimals))),
                  Expanded(
                    child: _metric(
                      'Qtd. restante',
                      '$qtyRest',
                      valueStyle: order.quantForeseen! > order.quantAccomplished! ? TextStyles.listContentLargeWarning : TextStyles.listContentLargeSuccess,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _metric('Vlr. previsto', Utils.currencyFormatTwoDigit(order.valueForeseen))),
                  Expanded(child: _metric('Vlr. realizado', Utils.currencyFormatTwoDigit(order.valueAccomplished))),
                  Expanded(
                    child: _metric(
                      'Vlr. restante',
                      Utils.currencyFormatTwoDigit(valueRest),
                      valueStyle: order.valueForeseen! > order.valueAccomplished! ? TextStyles.listContentLargeWarning : TextStyles.listContentLargeSuccess,
                    ),
                  ),
                  const Expanded(child: SizedBox.shrink()),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ),
            ],
          ),
        ),
      );
  }

  Widget _compactTile() {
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
