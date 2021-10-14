import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class PriceListListTile extends StatelessWidget {
  final PriceList priceList;
  final VoidCallback? onTap;

  const PriceListListTile({
    Key? key,
    required this.priceList,
    this.onTap,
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
              '${priceList.priceListId} - ${priceList.name}',
              style: TextStyles.listTitle,
            ),
          ],
        ),
      ),
    );
  }
}
