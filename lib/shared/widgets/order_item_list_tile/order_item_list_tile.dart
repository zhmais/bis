import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/dismissible_background/dismissible_background.dart';
import 'package:flutter/material.dart';

class OrderItemListTile extends StatelessWidget {
  final OrderItem orderItem;
  final VoidCallback? onTap;
  final Function(DismissDirection)? onDismissed;
  final bool enabled;

  const OrderItemListTile({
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
        enabled
            ? Dismissible(
                key: Key(orderItem.hashCode.toString()),
                direction: DismissDirection.endToStart,
                background: DismissibleBackground(),
                onDismissed: onDismissed,
                child: _listTile())
            : _listTile(),
      ],
    );
  }

  Widget _listTile() {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${orderItem.productId} - ${orderItem.productName}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.listTitle,
            ),
            SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Marca',
                        style: TextStyles.listLabel,
                      ),
                      Text(
                        orderItem.brandName,
                        style: TextStyles.listContent,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Família',
                        style: TextStyles.listLabel,
                      ),
                      Text(
                        orderItem.familyName,
                        style: TextStyles.listContent,
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quantidade',
                        style: TextStyles.listLabel,
                      ),
                      Text(
                        Utils.decimalFormat(orderItem.quantity,
                            decimals: Settings.instance.quantityDecimals),
                        style: TextStyles.listContent,
                      )
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preço de Tabela',
                        style: TextStyles.listLabel,
                      ),
                      Text(
                        Utils.currencyFormatTwoDigit(orderItem.tagPrice),
                        style: TextStyles.listContent,
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Desconto',
                        style: TextStyles.listLabel,
                      ),
                      Text(
                        Utils.currencyFormatTwoDigit(orderItem.discountValue),
                        style: TextStyles.listContent,
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preço Liquido',
                        style: TextStyles.listLabel,
                      ),
                      Text(
                        Utils.currencyFormatTwoDigit(
                            orderItem.tagPrice - orderItem.discountValue),
                        style: TextStyles.listContent,
                      )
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
