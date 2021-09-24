import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_symbols.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/dismissible_background/dismissible_background.dart';
import 'package:flutter/material.dart';

class OrderItemListTile2 extends StatelessWidget {
  final OrderItem orderItem;
  final VoidCallback? onTap;
  final Function(DismissDirection)? onDismissed;
  final bool enabled;

  const OrderItemListTile2({
    Key? key,
    required this.orderItem,
    required this.onTap,
    required this.onDismissed,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            child: enabled
                ? Dismissible(
                    key: Key(orderItem.hashCode.toString()),
                    direction: DismissDirection.endToStart,
                    background: DismissibleBackground(),
                    onDismissed: onDismissed,
                    child: _listTile())
                : _listTile()),
      ],
    );
  }

  ListTile _listTile() {
    return ListTile(
      title: Text(
          '${orderItem.productId} ${AppSymbols.bullet} ${orderItem.productName}'),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Marca',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.paoloVeroneseGreen,
                        ),
                      ),
                      Text(orderItem.brandName),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Família',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.paoloVeroneseGreen,
                        ),
                      ),
                      Text(orderItem.familyName)
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quantidade',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.paoloVeroneseGreen,
                        ),
                      ),
                      Text(Utils.decimalFormat(orderItem.quantity, decimals: 2))
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preço de Tabela',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.paoloVeroneseGreen,
                        ),
                      ),
                      Text(Utils.currencyFormatTwoDigit(
                          orderItem.tagPrice * orderItem.quantity))
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Valor de Desconto',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.paoloVeroneseGreen,
                        ),
                      ),
                      Text(Utils.currencyFormatTwoDigit(
                          orderItem.discountValue * orderItem.quantity))
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preço Liquido',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.paoloVeroneseGreen,
                        ),
                      ),
                      Text(Utils.currencyFormatTwoDigit(
                          (orderItem.tagPrice * orderItem.quantity) -
                              (orderItem.discountValue * orderItem.quantity)))
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      onTap: enabled ? onTap : null,
    );
  }
}
