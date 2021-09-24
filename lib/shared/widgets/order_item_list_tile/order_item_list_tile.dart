import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_symbols.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';

class OrderItemListTile extends StatelessWidget {
  final int productId;
  final String productName;
  final String brandName;
  final int quantity;
  final double unitSalePrice;
  const OrderItemListTile(
      {Key? key,
      required this.productId,
      required this.productName,
      required this.brandName,
      required this.quantity,
      required this.unitSalePrice})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$productId ${AppSymbols.bullet} $productName',
            style: TextStyles.listText,
          ),
          SizedBox(height: 2),
          Text(
            brandName,
            style: TextStyles.listText,
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                  child: Text('$quantity\t\t\tx', style: TextStyles.listText)),
              Expanded(
                  child: Text(
                '${Utils.currencyFormatFourDigit(unitSalePrice)}',
                style: TextStyles.listText,
              )),
              Expanded(
                child: Text(
                  '${Utils.currencyFormatTwoDigit(unitSalePrice * quantity)}',
                  style: TextStyles.listText,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          DottedLine(
              direction: Axis.horizontal,
              lineThickness: 2,
              dashLength: 4,
              dashColor: AppColors.stroke)
        ],
      ),
    );
  }
}
