import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderListTile extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const OrderListTile({Key? key, required this.order, required this.onTap}) : super(key: key);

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
      final status = order.synced
          ? 'Enviado${order.id == null ? '' : ' · ${order.id}'}'
          : (order.type == 'O'
              ? 'Orçamento'
              : (order.draft ? 'Rascunho' : 'Envio pendente'));
      final statusColor = order.synced
          ? Colors.green
          : (order.type == 'O'
              ? Colors.amber[700]
              : (order.draft ? Colors.blueGrey : Colors.red));
      return InkWell(
        onTap: onTap,
        hoverColor: AppColors.middleBlueGreen.withValues(alpha: 0.28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order.customerId} - ${order.customerFantasyName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.listTitle,
                    ),
                    Text(
                      '${order.companyUnitId} - ${order.companyUnitName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.listContent,
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  '${order.type} - ${order.typeName}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.listContent,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  order.dateCreated != null ? DateFormat('dd/MM/yyyy HH:mm').format(order.dateCreated!) : '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.listContent,
                ),
              ),
              Flexible(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: const BorderRadius.all(Radius.circular(4)),
                    ),
                    child: Text(
                      status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.listContentBackground,
                    ),
                  ),
                ),
              ),
              Flexible(
                flex: 2,
                child: Text(
                  Utils.currencyFormatTwoDigit(order.total, showSymbol: true),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.listTitle,
                ),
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
            Text(
              '${order.customerId} - ${order.customerFantasyName}',
              style: TextStyles.listTitle,
            ),
            SizedBox(height: 2),
            Text(
              '${order.companyUnitId} - ${order.companyUnitName}',
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Text(
              '${order.type} - ${order.typeName}',
              style: TextStyles.listLabelBold,
            ),
            SizedBox(height: 2),
            Text(
              '${order.priceListCode} - ${order.priceListName}',
              style: TextStyles.listContent,
            ),
            Visibility(
              visible: order.type != 'B',
              child: SizedBox(height: 2),
            ),
            Visibility(
              visible: order.type != 'B',
              child: Text(
                '${order.paymentTermId} - ${order.paymentTermName}',
                style: TextStyles.listContent,
              ),
            ),
            SizedBox(height: 2),
            Visibility(
              visible: order.dateCreated != null,
              child: Text(
                order.dateCreated != null ? '${DateFormat('dd-MM-yyyy HH:mm:ss').format(order.dateCreated!)}' : '',
                style: TextStyles.listContent,
              ),
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                  child: Row(
                    children: [
                      Icon(
                        order.synced
                            ? Icons.sync_rounded
                            : (order.type == 'O'
                                ? Icons.add_shopping_cart_sharp
                                : (order.draft ? Icons.edit_note_rounded : Icons.sync_problem_rounded)),
                        color: AppColors.background,
                        size: 14,
                      ),
                      SizedBox(width: 8),
                      Text(
                        order.synced
                            ? 'Enviado - Pedido: ${order.id}'
                            : (order.type == 'O'
                                ? 'Orçamento'
                                : (order.draft ? 'Rascunho' : 'Envio pendente')),
                        style: TextStyles.listContentBackground,
                      ),
                    ],
                  ),
                  decoration: BoxDecoration(
                    color: order.synced
                        ? Colors.green
                        : (order.type == 'O'
                            ? Colors.amber[700]
                            : (order.draft ? Colors.blueGrey : Colors.red)),
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                  ),
                ),
                Expanded(
                  child: Text(
                    Utils.currencyFormatTwoDigit(order.total, showSymbol: true),
                    style: TextStyles.listTitle,
                    textAlign: TextAlign.end,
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

