import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/order_type.dart';

class PriceListSearchArguments {
  final String? onSelectPushToRoute;
  final CompanyUnit? companyUnit;
  final Customer? customer;
  final OrderType? orderType;
  final List<OrderItem>? items;
  PriceListSearchArguments({
    this.onSelectPushToRoute,
    this.companyUnit,
    this.customer,
    this.orderType,
    this.items,
  });
}
