import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_symbols.dart';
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
    return ListTile(
        isThreeLine: true,
        title: Text(
            '${paymentTerm.paymentTermId} ${AppSymbols.bullet} ${paymentTerm.name}'),
        subtitle: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prazo Médio',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.paoloVeroneseGreen,
                    ),
                  ),
                  Text('${paymentTerm.mediumTerm} dias')
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Desconto ',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.paoloVeroneseGreen,
                    ),
                  ),
                  Text('${paymentTerm.discountPercentage}%')
                ],
              ),
            )
          ],
        ),
        onTap: onTap);
  }
}
