import 'package:bis/apis/app/methods/get_orders.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SaleListTile extends StatelessWidget {
  final OrderResponse order;
  final VoidCallback? onTap;
  const SaleListTile({Key? key, required this.order, this.onTap}) : super(key: key);

  Widget _metric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyles.listLabel),
        Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyles.listContentLarge),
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
      return InkWell(
        onTap: onTap,
        hoverColor: AppColors.middleBlueGreen.withValues(alpha: 0.28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${order.customerId} - ${order.partnerName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.listTitle),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _metric('Unidade', '${order.companyUnitId} - ${order.companyUnitSocialName}')),
                  Expanded(child: _metric('Representante', '${order.representativeId} - ${order.representativeName}')),
                  Expanded(child: _metric('Data', order.issueDate == null ? '' : DateFormat('dd/MM/yyyy').format(order.issueDate!))),
                  Expanded(child: _metric('Número', '${order.orderId}')),
                  Expanded(child: _metric('Movimento', '${order.type} - ${order.typeName ?? ''}')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _metric('Total bruto', Utils.currencyFormatTwoDigit(order.grossValue))),
                  Expanded(child: _metric('Desconto', Utils.currencyFormatTwoDigit(order.discountValue))),
                  Expanded(child: _metric('Total líquido', Utils.currencyFormatTwoDigit(order.value))),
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
            Text('${order.customerId} - ${order.partnerName}', style: TextStyles.listTitle),
            SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Unidade', style: TextStyles.listLabelBold),
                      Text('${order.companyUnitId} - ${order.companyUnitSocialName}', style: TextStyles.listContent),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Representante', style: TextStyles.listLabelBold),
                      Text('${order.representativeId} - ${order.representativeName}', style: TextStyles.listContent),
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
                      Text('Data', style: TextStyles.listLabel),
                      Text(order.issueDate == null ? '' : DateFormat('dd-MM-yyyy').format(order.issueDate!), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Número', style: TextStyles.listLabel),
                      Text('${order.orderId}', style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Movimento', style: TextStyles.listLabel),
                      Text('${order.type} - ${order.typeName ?? ''}', style: TextStyles.listContentLarge),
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
                      Text('Total Bruto', style: TextStyles.listLabel),
                      Text(Utils.currencyFormatTwoDigit(order.grossValue), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Desconto', style: TextStyles.listLabel),
                      Text(Utils.currencyFormatTwoDigit(order.discountValue), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Liquido', style: TextStyles.listLabel),
                      Text(Utils.currencyFormatTwoDigit(order.value), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
