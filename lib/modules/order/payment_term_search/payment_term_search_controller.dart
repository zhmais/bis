import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentTermSearchController {
  final Map<String, dynamic> arguments;
  final queryController = TextEditingController();

  int get companyUnitId => arguments['companyUnitId'];
  int get customerId => arguments['customerId'];
  int get priceListId => arguments['priceListId'];

  PaymentTermSearchController(this.arguments) {}

  List<PaymentTerm> _paymentTerms = [];
  List<PaymentTerm> get paymentTerms => _paymentTerms;

  Future<void> search() async {
    final query = queryController.text;
    _paymentTerms = await PaymentTermRepository.instance
        .query(companyUnitId: companyUnitId, name: query);
  }

  Future<void> select(BuildContext context, PaymentTerm select) async {
    final user = await getUser();

    var order = Order(
        companyUnitId: companyUnitId,
        representativeId: int.parse(user.representativeId),
        representativeOrderId: int.parse(user.representativeId),
        customerId: customerId,
        userId: int.parse(user.representativeId),
        priceListId: priceListId,
        paymentTermId: select.id,
        discountValue: 0.0,
        draft: true,
        synced: false);
    final orderId = await OrderRepository.instance.insert(order);
    order = order.copyWith(id: orderId);

    arguments['paymentTermId'] = select.id;
    arguments['orderId'] = orderId;
    Navigator.pushNamed(context, '/order_order', arguments: arguments);
  }

  Future<UserModel> getUser() async {
    final instance = await SharedPreferences.getInstance();
    final json = instance.get('user') as String;
    return UserModel.fromJson(json);
  }
}
