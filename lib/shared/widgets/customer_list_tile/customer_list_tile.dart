import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';

class CustomerListTile extends StatelessWidget {
  final Customer customer;
  final VoidCallback? onTap;

  const CustomerListTile({
    Key? key,
    required this.customer,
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
              '${customer.customerId ?? customer.id} - ${customer.fantasyName}',
              style: TextStyles.listTitle,
            ),
            SizedBox(height: 2),
            Text(
              customer.socialName,
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Text(
              customer.document.toString().length == 14 && UtilBrasilFields.isCNPJValido(customer.document.toString()) ? UtilBrasilFields.obterCnpj(customer.document.toString()) : (customer.document.toString().length == 11 && UtilBrasilFields.isCPFValido(customer.document.toString()) ? UtilBrasilFields.obterCpf(customer.document.toString()) : customer.document.toString()),
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Text(
              '${customer.cityName} / ${customer.uf}',
              style: TextStyles.listContent,
            ),
          ],
        ),
      ),
    );
  }
}
