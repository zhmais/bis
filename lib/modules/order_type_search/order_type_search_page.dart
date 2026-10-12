import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'order_type_search_arguments.dart';
import 'order_type_search_controller.dart';

class OrderTypeSearchPage extends StatefulWidget {
  final OrderTypeSearchArguments? arguments;

  const OrderTypeSearchPage({Key? key, this.arguments}) : super(key: key);

  @override
  _OrderTypeSearchPageState createState() => _OrderTypeSearchPageState();
}

class _OrderTypeSearchPageState extends State<OrderTypeSearchPage> {
  late OrderTypeSearchController controller;
  late OrderTypeSearchArguments arguments;

  @override
  void initState() {
    controller = OrderTypeSearchController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //Passa argumentos de consulta ou de pedido
    final types = OrderType.types(widget.arguments == null ? 'C' : widget.arguments!.type ?? 'P');

    return AppScaffold(
      appBar: AppBarWidget(title: 'Tipos de Movimento'),
      body: ListView.separated(
          itemCount: types.length,
          separatorBuilder: (_, __) => Divider(),
          itemBuilder: (context, index) {
            final e = types[index];
            return ListTile(
              title: Text(
                '${e.value} - ${e.label}',
                style: TextStyles.listTitle,
              ),
              onTap: () => controller.select(
                context,
                e,
                route: widget.arguments?.onSelectPushToRoute,
                companyUnit: widget.arguments?.companyUnit,
                customer: widget.arguments?.customer,
                items: widget.arguments?.items,
              ),
            );
          }),
    );
  }
}
