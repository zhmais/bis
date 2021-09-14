import 'package:bis/shared/models/product.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';

class ProductListTile extends StatelessWidget {
  final Product product;
  const ProductListTile({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: ListTile(
            title: Text(product.name),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(product.brandName)),
                      Expanded(child: Text(product.familyName))
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.inventory_2_rounded,
                        color: AppColors.stroke,
                        size: 15,
                      ),
                      SizedBox(width: 4),
                      Text(Utils.decimalFormat(product.stock, decimals: 2)),
                      Expanded(
                          child: Text(
                        Utils.currencyFormatTwoDigit(product.tagPrice),
                        style: TextStyles.inputTitle,
                        textAlign: TextAlign.end,
                      ))
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
        ),
      ],
    );
  }
}
