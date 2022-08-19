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
    return queryResult.isNotEmpty ? queryResult.map((e) => PaymentTerm.fromMap(e)).toList() : [];
  }

  Future<PaymentTerm?> findById(int id) async {
    final db = await DBProvider.instance.database;
    final queryResult = await db.query(tableName, where: 'id = ?', whereArgs: [id]);
    return queryResult.isNotEmpty ? PaymentTerm.fromMap(queryResult.single) : null;
  }

  Future<PaymentTerm?> findByPaymentTermId(int paymentTermId) async {
    //Caso seja bonificação cria uma condição zero.
    if (paymentTermId == 0) {
      return PaymentTerm(
        id: 0,
        companyUnitId: 0,
        paymentTermId: 0,
        name: 'Bonificação',
        discountPercentage: 0,
        maximumDiscountPercentage: 0,
        mediumTerm: 0,
        grupoCondicao: '',
      );
    } else {
      final db = await DBProvider.instance.database;
      final queryResult = await db.query(tableName, where: 'paymentTermId = ?', whereArgs: [paymentTermId]);
      return queryResult.isNotEmpty ? PaymentTerm.fromMap(queryResult.single) : null;
    }
  }

  Future<List<PaymentTerm>> query({
    required int companyUnitId,
    required String grupoCondicao,
    int? paymentTermId,
    String? name,
  }) async {
    final db = await DBProvider.instance.database;
    final where = "companyUnitId = $companyUnitId AND grupoCondicao = '$grupoCondicao' AND (paymentTermId = $paymentTermId OR name LIKE '%${name ?? ''}%')";
    final orderBy = "name";

    var queryResult = await db.query(tableName, where: where, orderBy: orderBy);
    return queryResult.isNotEmpty ? queryResult.map((e) => PaymentTerm.fromMap(e)).toList() : [];
  }

  Future<List<PaymentTerm>> queryPermitted({
    required List<int> permittedIds,
    required int companyUnitId,
    required String grupoCondicao,
    int? paymentTermId,
    String? name,
  }) async {
    final ids = List.filled(permittedIds.length, permittedIds.forEach((e) {
      e.toString();
    })).join(',');

    final db = await DBProvider.instance.database;
    final where = "paymentTermId IN ($ids) AND companyUnitId = $companyUnitId AND grupoCondicao = '$grupoCondicao' AND (paymentTermId = $paymentTermId OR name LIKE '%${name ?? ''}%')";
    final orderBy = "name";

    var queryResult = await db.query(tableName, where: where, orderBy: orderBy);

    return queryResult.isNotEmpty ? queryResult.map((e) => PaymentTerm.fromMap(e)).toList() : [];
  }

  Future<void> batchUpdateData(List<GetPaymentTermResponse> paymentTerms) async {
    final db = await DBProvider.instance.database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete(tableName,
          where: 'companyUnitId NOT IN (${paymentTerms.map((e) => '\'${e.companyUnitId}\'').toSet().join(', ')}) '
              'AND paymentTermId NOT IN (${paymentTerms.map((e) => '\'${e.paymentTermId}\'').toSet().join(', ')})');

      for (final pt in paymentTerms) {
        batch.execute(
            'INSERT OR REPLACE INTO $tableName (id, companyUnitId, paymentTermId, name, discountPercentage, maximumDiscountPercentage, mediumTerm, grupoCondicao) '
            'VALUES ((SELECT id FROM $tableName WHERE companyUnitId = ? AND paymentTermId = ?), ?, ?, ?, ?, ?, ?, ?);',
            [pt.companyUnitId, pt.paymentTermId, pt.companyUnitId, pt.paymentTermId, pt.name, pt.discountPercentage, pt.maximumDiscountPercentage, pt.mediumTerm, pt.grupoCondicao]);
      }
      await batch.commit(noResult: true);
    });
  }
}
