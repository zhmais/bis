import 'package:bis/shared/models/order_item.dart';

class CompanyUnitSearchArguments {
  final String? onSelectPushToRoute;
  final List<OrderItem>? items;

  CompanyUnitSearchArguments({this.onSelectPushToRoute, this.items});
}
