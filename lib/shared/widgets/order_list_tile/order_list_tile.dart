import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';

class OrderListTile extends StatelessWidget {
  final Order order;
  const OrderListTile({Key? key, required this.order}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          title: Text(order.customerFantasyName),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(order.paymentTermName),
              SizedBox(height: 4),
              Row(
                children: [
                  Row(
                    children: [
                      Container(
                        child: Padding(
                          padding: const EdgeInsets.all(1),
                          child: Icon(
                            order.synced
                                ? Icons.sync_rounded
                                : Icons.sync_problem_rounded,
                            color: AppColors.background,
                          ),
                        ),
                        decoration: BoxDecoration(
                            color: order.synced ? Colors.green : Colors.red,
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      SizedBox(width: 8),
                      Text(order.synced ? 'Enviado' : 'Envio pendente'),
                    ],
                  ),
                  Expanded(
                    child: Text(
                      Utils.currencyFormatTwoDigit(order.total,
                          showSymbol: true),
                      style: TextStyles.inputTitle,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
        )
      ],
    );
  }
}
