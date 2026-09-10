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
              '${customer.customerId ?? customer.id} - ${_customerTitle(customer)}',
              style: TextStyles.listTitle,
            ),
            SizedBox(height: 2),
            if (_shouldShowSocialName(customer))
              Text(
                customer.socialName,
                style: TextStyles.listContent,
              ),
            SizedBox(height: 2),
            Text(
              customer.document.toString().length == 14 && UtilBrasilFields.isCNPJValido(customer.document.toString()) ? UtilBrasilFields.obterCnpj(customer.document.toString()) : (customer.document.toString().length == 11 && UtilBrasilFields.isCPFValido(customer.document.toString()) ? UtilBrasilFields.obterCpf(customer.document.toString()) : (customer.document != null ? customer.document.toString() : '')),
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Text(
              '${customer.cityName} / ${customer.uf}',
              style: TextStyles.listContent,
            ),
            SizedBox(height: 2),
            Visibility(
              visible: customer.quantTitlesDelay != null && customer.quantTitlesDelay! > 0,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  'Em atraso',
                  textAlign: TextAlign.end,
                  style: TextStyles.listContentLargeDanger,
                ),
              ),
            ),
            Visibility(
              visible: (customer.quantTitlesDelay == 0 || customer.quantTitlesDelay == null) && customer.quantTitlesAlert != null && customer.quantTitlesAlert! > 0,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  'Em alerta',
                  textAlign: TextAlign.end,
                  style: TextStyles.listContentLargeWarning,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _customerTitle(Customer customer) {
    final fantasy = customer.fantasyName.trim();
    final social = customer.socialName.trim();
    if (fantasy.isNotEmpty && fantasy.toUpperCase() != social.toUpperCase()) {
      return fantasy;
    }
    return social.isNotEmpty ? social : fantasy;
  }

  bool _shouldShowSocialName(Customer customer) {
    final fantasy = customer.fantasyName.trim();
    final social = customer.socialName.trim();
    if (social.isEmpty || fantasy.isEmpty) return false;
    return fantasy.toUpperCase() != social.toUpperCase();
  }
}
