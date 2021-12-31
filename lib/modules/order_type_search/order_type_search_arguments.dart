import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order_item.dart';

class OrderTypeSearchArguments {
  final String? onSelectPushToRoute;
  final CompanyUnit? companyUnit;
  final Customer? customer;
  final List<OrderItem>? items;
  final String? type;

  OrderTypeSearchArguments({
    this.onSelectPushToRoute,
    this.companyUnit,
    this.customer,
    this.items,
    this.type,
  });
}
