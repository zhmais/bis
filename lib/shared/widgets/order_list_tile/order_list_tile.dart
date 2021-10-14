import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';

class OrderListTile extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const OrderListTile({
    Key? key,
    required this.order,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order.customerFantasyName,
              style: TextStyles.listTitle,
            ),
            SizedBox(height: 2),
            Text(
              order.paymentTermName,
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                  child: Row(
                    children: [
                      Icon(
                        order.synced
                            ? Icons.sync_rounded
                            : Icons.sync_problem_rounded,
                        color: AppColors.background,
                        size: 14,
                      ),
                      SizedBox(width: 8),
                      Text(
                        order.synced ? 'Enviado' : 'Envio pendente',
                        style: TextStyles.listContentBackground,
                      ),
                    ],
                  ),
                  decoration: BoxDecoration(
                    color: order.synced ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                  ),
                ),
                Expanded(
                  child: Text(
                    Utils.currencyFormatTwoDigit(order.total, showSymbol: true),
                    style: TextStyles.listContentLarge,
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
