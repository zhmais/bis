import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';

class PriceListSearchArguments {
  final String? onSelectPushToRoute;
  final CompanyUnit? companyUnit;
  final Customer? customer;

  PriceListSearchArguments({
    this.onSelectPushToRoute,
    this.companyUnit,
    this.customer,
  });
}
