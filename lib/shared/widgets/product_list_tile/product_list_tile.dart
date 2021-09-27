import 'package:bis/shared/models/product.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_symbols.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';

class ProductListTile extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductListTile({
    Key? key,
    required this.product,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: ListTile(
            title: Text(
              '${product.id} ${AppSymbols.bullet} ${product.name}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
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
                            Text(product.brandName),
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
                            Text(product.familyName)
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estoque',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.paoloVeroneseGreen,
                              ),
                            ),
                            Text('${product.stock}')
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
                            Text(Utils.currencyFormatTwoDigit(product.tagPrice))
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
                                product.discountValue))
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Preço com Desconto',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.paoloVeroneseGreen,
                              ),
                            ),
                            Text(Utils.currencyFormatTwoDigit(
                                product.tagPrice - product.discountValue))
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            onTap: onTap,
          ),
        ),
      ],
    );
  }
}
