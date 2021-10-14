import 'package:bis/shared/models/company_unit.dart';

class CustomerSearchArguments {
  final String? onSelectPushToRoute;
  final CompanyUnit? companyUnit;
  final bool? showAddButton;

  CustomerSearchArguments({
    this.onSelectPushToRoute,
    this.companyUnit,
    this.showAddButton,
  });
}
