import 'dart:convert';

class Order {
  final int? id;
  final int companyUnitId;
  final int representativeId;
  final int representativeOrderId;
  final int customerId;
  final int userId;
  final int priceListId;
  final int paymentTermId;
  final double discountValue;
  final String? note;
  final bool draft;
  final bool synced;
  Order({
    this.id,
    required this.companyUnitId,
    required this.representativeId,
    required this.representativeOrderId,
    required this.customerId,
    required this.userId,
    required this.priceListId,
    required this.paymentTermId,
    required this.discountValue,
    this.note,
    required this.draft,
    required this.synced,
  });

  Order copyWith({
    int? id,
    int? companyUnitId,
    int? representativeId,
    int? representativeOrderId,
    int? customerId,
    int? userId,
    int? priceListId,
    int? paymentTermId,
    double? discountValue,
    String? note,
    bool? draft,
    bool? synced,
  }) {
    return Order(
      id: id ?? this.id,
      companyUnitId: companyUnitId ?? this.companyUnitId,
      representativeId: representativeId ?? this.representativeId,
      representativeOrderId:
          representativeOrderId ?? this.representativeOrderId,
      customerId: customerId ?? this.customerId,
      userId: userId ?? this.userId,
      priceListId: priceListId ?? this.priceListId,
      paymentTermId: paymentTermId ?? this.paymentTermId,
      discountValue: discountValue ?? this.discountValue,
      note: note ?? this.note,
      draft: draft ?? this.draft,
      synced: synced ?? this.synced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyUnitId': companyUnitId,
      'representativeId': representativeId,
      'representativeOrderId': representativeOrderId,
      'customerId': customerId,
      'userId': userId,
      'priceListId': priceListId,
      'paymentTermId': paymentTermId,
      'discountValue': discountValue,
      'note': note,
      'draft': draft ? 1 : 0,
      'synced': synced ? 1 : 0,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      companyUnitId: map['companyUnitId'],
      representativeId: map['representativeId'],
      representativeOrderId: map['representativeOrderId'],
      customerId: map['customerId'],
      userId: map['userId'],
      priceListId: map['priceListId'],
      paymentTermId: map['paymentTermId'],
      discountValue: map['discountValue'],
      note: map['note'],
      draft: map['draft'] == 1,
      synced: map['synced'] == 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory Order.fromJson(String source) => Order.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Order(id: $id, companyUnitId: $companyUnitId, representativeId: $representativeId, representativeOrderId: $representativeOrderId, customerId: $customerId, userId: $userId, priceListId: $priceListId, paymentTermId: $paymentTermId, discountValue: $discountValue, note: $note, draft: $draft, synced: $synced)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Order &&
        other.id == id &&
        other.companyUnitId == companyUnitId &&
        other.representativeId == representativeId &&
        other.representativeOrderId == representativeOrderId &&
        other.customerId == customerId &&
        other.userId == userId &&
        other.priceListId == priceListId &&
        other.paymentTermId == paymentTermId &&
        other.discountValue == discountValue &&
        other.note == note &&
        other.draft == draft &&
        other.synced == synced;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        companyUnitId.hashCode ^
        representativeId.hashCode ^
        representativeOrderId.hashCode ^
        customerId.hashCode ^
        userId.hashCode ^
        priceListId.hashCode ^
        paymentTermId.hashCode ^
        discountValue.hashCode ^
        note.hashCode ^
        draft.hashCode ^
        synced.hashCode;
  }
}
