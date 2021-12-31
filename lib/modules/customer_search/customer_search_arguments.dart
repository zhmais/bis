import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/order_item.dart';

class CustomerSearchArguments {
  final String? onSelectPushToRoute;
  final CompanyUnit? companyUnit;
  final List<OrderItem>? items;
  final bool? showAddButton;

  CustomerSearchArguments({
    this.onSelectPushToRoute,
    this.companyUnit,
    this.items,
    this.showAddButton,
  });
}
