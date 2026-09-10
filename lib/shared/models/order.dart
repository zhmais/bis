import 'dart:convert';

class Order {
  final int? id;
  final int companyUnitId;
  final String? companyUnitName;
  final int representativeId;
  final int representativeOrderId;
  final int customerId;
  final String customerFantasyName;
  final int userId;
  final int priceListId;
  final String? priceListCode;
  final String? priceListName;
  final int paymentTermId;
  final String paymentTermName;
  final double discountValue;
  final double discountPercentage;
  final String? note;
  final String? noteInvoice;
  final int itensCount;
  final double total;
  final String? type;
  final String? typeName;
  final bool draft;
  final bool synced;
  final DateTime? dateCreated;
  late final String? photo01;
  final String? photo02;
  final String? customerOrderId;
  final double discountGeneralValue;
  final double discountGeneralPercentage;
  Order({
    this.id,
    required this.companyUnitId,
    this.companyUnitName,
    required this.representativeId,
    required this.representativeOrderId,
    required this.customerId,
    required this.customerFantasyName,
    required this.userId,
    required this.priceListId,
    this.priceListCode,
    this.priceListName,
    required this.paymentTermId,
    required this.paymentTermName,
    required this.discountValue,
    required this.discountPercentage,
    this.note,
    this.noteInvoice,
    required this.itensCount,
    required this.total,
    required this.type,
    required this.typeName,
    required this.draft,
    required this.synced,
    this.dateCreated,
    this.photo01,
    this.photo02,
    this.customerOrderId,
    required this.discountGeneralValue,
    required this.discountGeneralPercentage,
  });

  Order copyWith({
    int? id,
    int? companyUnitId,
    String? companyUnitName,
    int? representativeId,
    int? representativeOrderId,
    int? customerId,
    String? customerFantasyName,
    int? userId,
    int? priceListId,
    String? priceListCode,
    String? priceListName,
    int? paymentTermId,
    String? paymentTermName,
    double? discountValue,
    double? discountPercentage,
    String? note,
    String? noteInvoice,
    int? itensCount,
    double? total,
    String? type,
    String? typeName,
    bool? draft,
    bool? synced,
    DateTime? dateCreated,
    String? photo01,
    String? photo02,
    String? customerOrderId,
    double? discountGeneralValue,
    double? discountGeneralPercentage,
  }) {
    return Order(
        id: id ?? this.id,
        companyUnitId: companyUnitId ?? this.companyUnitId,
        companyUnitName: companyUnitName ?? this.companyUnitName,
        representativeId: representativeId ?? this.representativeId,
        representativeOrderId: representativeOrderId ?? this.representativeOrderId,
        customerId: customerId ?? this.customerId,
        customerFantasyName: customerFantasyName ?? this.customerFantasyName,
        userId: userId ?? this.userId,
        priceListId: priceListId ?? this.priceListId,
        priceListCode: priceListCode ?? this.priceListCode,
        priceListName: priceListName ?? this.priceListName,
        paymentTermId: paymentTermId ?? this.paymentTermId,
        paymentTermName: paymentTermName ?? this.paymentTermName,
        discountValue: discountValue ?? this.discountValue,
        discountPercentage: discountPercentage ?? this.discountPercentage,
        note: note ?? this.note,
        noteInvoice: noteInvoice ?? this.noteInvoice,
        itensCount: itensCount ?? this.itensCount,
        total: total ?? this.total,
        type: type ?? this.type,
        typeName: typeName ?? this.typeName,
        draft: draft ?? this.draft,
        synced: synced ?? this.synced,
        dateCreated: dateCreated ?? this.dateCreated,
        photo01: photo01 ?? this.photo01,
        photo02: photo02 ?? this.photo02,
        customerOrderId: customerOrderId ?? this.customerOrderId,
        discountGeneralValue: discountGeneralValue ?? this.discountGeneralValue,
        discountGeneralPercentage: discountGeneralPercentage ?? this.discountGeneralPercentage);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyUnitId': companyUnitId,
      'companyUnitName': companyUnitName,
      'representativeId': representativeId,
      'representativeOrderId': representativeOrderId,
      'customerId': customerId,
      'customerFantasyName': customerFantasyName,
      'userId': userId,
      'priceListId': priceListId,
      'priceListCode': priceListCode,
      'priceListName': priceListName,
      'paymentTermId': paymentTermId,
      'paymentTermName': paymentTermName,
      'discountValue': discountValue,
      'discountPercentage': discountPercentage,
      'note': note,
      'noteInvoice': noteInvoice,
      'itensCount': itensCount,
      'total': total,
      'type': type,
      'typeName': typeName,
      'draft': draft ? 1 : 0,
      'synced': synced ? 1 : 0,
      'dateCreated': dateCreated?.millisecondsSinceEpoch,
      'photo01': photo01 ?? '',
      'photo02': photo02 ?? '',
      'customerOrderId': customerOrderId ?? '',
      'discountGeneralValue': discountGeneralValue,
      'discountGeneralPercentage': discountGeneralPercentage,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      companyUnitId: map['companyUnitId'],
      companyUnitName: map['companyUnitName'],
      representativeId: map['representativeId'],
      representativeOrderId: map['representativeOrderId'],
      customerId: map['customerId'],
      customerFantasyName: map['customerFantasyName'],
      userId: map['userId'],
      priceListId: map['priceListId'],
      priceListCode: map['priceListCode'],
      priceListName: map['priceListName'],
      paymentTermId: map['paymentTermId'],
      paymentTermName: map['paymentTermName'],
      discountValue: map['discountValue'],
      discountPercentage: map['discountPercentage'],
      note: map['note'],
      noteInvoice: map['noteInvoice'],
      itensCount: map['itensCount'],
      total: map['total'],
      type: map['type'],
      typeName: map['typeName'],
      draft: map['draft'] == 1,
      synced: map['synced'] == 1,
      dateCreated: parseDateCreated(map['dateCreated'] ?? map['datecreated']),
      photo01: map['photo01'],
      photo02: map['photo02'],
      customerOrderId: map['customerOrderId'],
      discountGeneralValue: map['discountGeneralValue'],
      discountGeneralPercentage: map['discountGeneralPercentage'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Order.fromJson(String source) => Order.fromMap(json.decode(source));

  static DateTime? parseDateCreated(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    int? n;
    if (value is int) {
      n = value;
    } else if (value is num) {
      n = value.round();
    } else {
      n = int.tryParse(value.toString().trim());
    }
    if (n == null || n == 0) return null;
    // Valores antigos podem estar em segundos (10 dígitos) em vez de milissegundos.
    if (n.abs() < 100000000000) {
      n *= 1000;
    }
    return DateTime.fromMillisecondsSinceEpoch(n);
  }

  bool get isTodaySale {
    final t = (type ?? '').trim().toUpperCase();
    if (t != 'V') return false;
    final date = dateCreated?.toLocal();
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  @override
  String toString() {
    return 'Order(id: $id, companyUnitId: $companyUnitId, companyUnitName: $companyUnitName, representativeId: $representativeId, representativeOrderId: $representativeOrderId, customerId: $customerId, customerFantasyName: $customerFantasyName, userId: $userId, priceListId: $priceListId, priceListCode: $priceListCode, priceListName: $priceListName, paymentTermId: $paymentTermId, paymentTermName: $paymentTermName, discountValue: $discountValue, discountPercentage: $discountPercentage, note: $note, noteInvoice: $noteInvoice, itensCount: $itensCount, total: $total, type: $type, typeName: $typeName, draft: $draft, synced: $synced, dateCreated: $dateCreated, photo01: $photo01, photo02: $photo02, customerOrderId: $customerOrderId, discountGeneralValue: $discountGeneralValue, discountGeneralPercentage: $discountGeneralPercentage)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Order &&
        other.id == id &&
        other.companyUnitId == companyUnitId &&
        other.companyUnitName == companyUnitName &&
        other.representativeId == representativeId &&
        other.representativeOrderId == representativeOrderId &&
        other.customerId == customerId &&
        other.customerFantasyName == customerFantasyName &&
        other.userId == userId &&
        other.priceListId == priceListId &&
        other.priceListCode == priceListCode &&
        other.priceListName == priceListName &&
        other.paymentTermId == paymentTermId &&
        other.paymentTermName == paymentTermName &&
        other.discountValue == discountValue &&
        other.discountPercentage == discountPercentage &&
        other.note == note &&
        other.noteInvoice == noteInvoice &&
        other.itensCount == itensCount &&
        other.total == total &&
        other.type == type &&
        other.typeName == typeName &&
        other.draft == draft &&
        other.synced == synced &&
        other.dateCreated == dateCreated &&
        other.photo01 == photo01 &&
        other.photo02 == photo02 &&
        other.customerOrderId == customerOrderId &&
        other.discountGeneralValue == discountGeneralValue &&
        other.discountGeneralPercentage == discountGeneralPercentage;
  }

  @override
  int get hashCode {
    return id.hashCode ^ companyUnitId.hashCode ^ companyUnitName.hashCode ^ representativeId.hashCode ^ representativeOrderId.hashCode ^ customerId.hashCode ^ customerFantasyName.hashCode ^ userId.hashCode ^ priceListId.hashCode ^ priceListCode.hashCode ^ priceListName.hashCode ^ paymentTermId.hashCode ^ paymentTermName.hashCode ^ discountValue.hashCode ^ discountPercentage.hashCode ^ note.hashCode ^ noteInvoice.hashCode ^ itensCount.hashCode ^ total.hashCode ^ type.hashCode ^ typeName.hashCode ^ draft.hashCode ^ synced.hashCode ^ dateCreated.hashCode ^ photo01.hashCode ^ photo02.hashCode ^ customerOrderId.hashCode ^ discountGeneralPercentage.hashCode ^ discountGeneralValue.hashCode;
  }
}
