import 'package:bis/shared/models/product.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_symbols.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/shared/widgets/dismissible_photo/dismissible_photo.dart';
import 'package:flutter/material.dart';

class ProductListTile extends StatelessWidget {
  final Product product;
  final double paymentTermDiscount;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const ProductListTile({Key? key, required this.product, required this.paymentTermDiscount, this.onTap, this.onLongPress}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        product.urlImage1 != ''
            ? Dismissible(
                key: new Key(product.hashCode.toString()),
                direction: DismissDirection.endToStart,
                background: DismissiblePhoto(),
                confirmDismiss: (direction) async {
                  Navigator.pushNamed(context, '/product_photo', arguments: product.urlImage1);
                  return null;
                },
                child: _listTile(),
              )
            : _listTile(),
      ],
    );
  }

  Widget _listTile() {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${product.productId} ${AppSymbols.bullet} ${product.name}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.listTitle,
            ),
            Text(product.barCode),
            SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Marca', style: TextStyles.listLabel),
                      Text(product.brandName, style: TextStyles.listContent),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('Família', style: TextStyles.listLabel), Text(product.familyName, style: TextStyles.listContent)],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('Estoque', style: TextStyles.listLabel), Text(Utils.decimalFormat(product.stock, decimals: Settings.instance.quantityDecimals), style: TextStyles.listContent)],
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
                    children: [Text('Preço de Tabela', style: TextStyles.listLabel), Text(Utils.currencyFormatTwoDigit(product.tagPrice), style: TextStyles.listContent)],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Desconto', style: TextStyles.listLabel),
                      Text(
                          Utils.currencyFormatTwoDigit(
                            product.discountValue + (paymentTermDiscount > 0 ? product.tagPrice * paymentTermDiscount / 100 : 0),
                          ),
                          style: TextStyles.listContent)
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preço Final',
                        style: TextStyles.listLabel,
                      ),
                      Text(
                        Utils.currencyFormatTwoDigit(
                          product.tagPrice - (product.discountValue + (paymentTermDiscount > 0 ? product.tagPrice * paymentTermDiscount / 100 : 0)),
                        ),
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
