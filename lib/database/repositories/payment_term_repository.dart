import 'package:bis/apis/app/methods/get_payment_terms.dart';
import 'package:bis/database/db_provider.dart';
import 'package:bis/shared/models/payment_term.dart';

class PaymentTermRepository {
  PaymentTermRepository._();
  static final PaymentTermRepository instance = PaymentTermRepository._();
  final String tableName = 'payment_term';

  Future<List<PaymentTerm>> all() async {
    final db = await DBProvider.instance.database;
    var queryResult = await db.query(tableName, orderBy: 'paymentTermName');
    return queryResult.isNotEmpty
        ? queryResult.map((e) => PaymentTerm.fromMap(e)).toList()
        : [];
  }

  Future<void> batchInsert(List<GetPaymentTermResponse> paymentTerms) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final paymentTerm in paymentTerms) {
        batch.insert(tableName, {
          'companyUnitId': paymentTerm.companyUnitId,
          'paymentTermId': paymentTerm.paymentTermId,
          'name': paymentTerm.name,
          'discountPercentage': paymentTerm.discountPercentage,
          'mediumTerm': paymentTerm.mediumTerm,
        });
      }
      await batch.commit(noResult: true);
    });
  }
}
