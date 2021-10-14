import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/price_list.dart';

class PaymentTermSearchArguments {
  final String? onSelectPushToRoute;
  final CompanyUnit? companyUnit;
  final Customer? customer;
  final PriceList? priceList;

  PaymentTermSearchArguments({
    this.onSelectPushToRoute,
    this.companyUnit,
    this.customer,
    this.priceList,
  });
}
