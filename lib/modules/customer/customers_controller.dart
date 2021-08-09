import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/shared/models/customer_model.dart';

class CustomersController {
  List<CustomerModel> _customers = [];
  List<CustomerModel> get customers => _customers;

  Future<bool> build() async {
    await loadCustomers();
    return true;
  }

  Future<void> loadCustomers() async {
    final repo = CustomerRepository();
    _customers = await repo.all();
  }
}
