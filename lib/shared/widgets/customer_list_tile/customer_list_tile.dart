import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/themes/app_symbols.dart';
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
    return ListTile(
        isThreeLine: true,
        title: Text(
            '${customer.customerId ?? customer.id} ${AppSymbols.bullet} ${customer.fantasyName}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(customer.socialName),
            Text('${customer.cityName} / ${customer.uf}'),
          ],
        ),
        onTap: onTap);
  }
}
