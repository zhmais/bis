import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class PaymentTermListTile extends StatelessWidget {
  final PaymentTerm paymentTerm;
  final VoidCallback? onTap;

  const PaymentTermListTile({
    Key? key,
    required this.paymentTerm,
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
              '${paymentTerm.paymentTermId} - ${paymentTerm.name}',
              style: TextStyles.listTitle,
            ),
            SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prazo Médio',
                        style: TextStyles.listLabel,
                      ),
                      Text(
                        '${paymentTerm.mediumTerm} dias',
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
                        'Desconto ',
                        style: TextStyles.listLabel,
                      ),
                      Text(
                        '${paymentTerm.discountPercentage}%',
                        style: TextStyles.listContent,
                      )
                    ],
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
