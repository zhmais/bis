import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/widgets/divider/horizontal_divider.dart';
import 'package:flutter/material.dart';

class OrderTypeSearchPage extends StatelessWidget {
  const OrderTypeSearchPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final types = OrderType.types();

    return Scaffold(
      appBar: AppBar(
        title: Text('Tipo de Moviumento'),
      ),
      body: ListView.separated(
          itemCount: types.length,
          separatorBuilder: (_, __) => HorizontalDivider(),
          itemBuilder: (context, index) {
            final e = types[index];
            return ListTile(
              title: Text(e.label),
              onTap: () => Navigator.pop(context, e),
            );
          }),
    );
  }
}
