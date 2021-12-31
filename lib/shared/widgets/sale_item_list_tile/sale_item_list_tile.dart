import 'package:bis/apis/app/methods/get_orders_items.dart';
import 'package:bis/shared/themes/app_symbols.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';

import '../../settings.dart';

class SaleItemListTile extends StatelessWidget {
  final OrderItemsResponse orderItem;

  const SaleItemListTile({Key? key, required this.orderItem}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${orderItem.productId} ${AppSymbols.bullet} ${orderItem.productName}',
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
                    Text('Marca', style: TextStyles.listLabel),
                    Text(orderItem.brandName ?? '', style: TextStyles.listContentLarge),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('Família', style: TextStyles.listLabel), Text(orderItem.familyName ?? '', style: TextStyles.listContentLarge)],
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
                    Text('Pedido', style: TextStyles.listLabel),
                    Text('${orderItem.quantityRequired!.toStringAsFixed(Settings.instance.quantityDecimals)}', style: (orderItem.quantityRequired! != orderItem.quantityDelivery! ? TextStyles.listContentLargeDanger : TextStyles.listContentLargeSuccess)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Entregue', style: TextStyles.listLabel),
                    Text('${orderItem.quantityDelivery!.toStringAsFixed(Settings.instance.quantityDecimals)}', style: (orderItem.quantityRequired! != orderItem.quantityDelivery! ? TextStyles.listContentLargeDanger : TextStyles.listContentLargeSuccess)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Unitário', style: TextStyles.listLabel),
                    Text(Utils.currencyFormatTwoDigit(orderItem.valueUnit), style: TextStyles.listContentLarge),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total', style: TextStyles.listLabel),
                    Text(Utils.currencyFormatTwoDigit(orderItem.valueTotal), style: TextStyles.listContentLarge),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
