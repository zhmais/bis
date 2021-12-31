import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';

class PaymentTermSearchArguments {
  final String? onSelectPushToRoute;
  final CompanyUnit? companyUnit;
  final Customer? customer;
  final PriceList? priceList;
  final PaymentTerm? paymentTerm;
  final OrderType? orderType;
  final List<OrderItem>? items;

  PaymentTermSearchArguments({
    this.onSelectPushToRoute,
    this.companyUnit,
    this.customer,
    this.priceList,
    this.paymentTerm,
    this.orderType,
    this.items,
  });
}
