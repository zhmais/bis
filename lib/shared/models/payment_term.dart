import 'dart:convert';

class PaymentTerm {
  final int id;
  final int companyUnitId;
  final int paymentTermId;
  final String name;
  final double discountPercentage;
  final int mediumTerm;
  PaymentTerm({
    required this.id,
    required this.companyUnitId,
    required this.paymentTermId,
    required this.name,
    required this.discountPercentage,
    required this.mediumTerm,
  });

  PaymentTerm copyWith({
    int? id,
    int? companyUnitId,
    int? paymentTermId,
    String? name,
    double? discountPercentage,
    int? mediumTerm,
  }) {
    return PaymentTerm(
      id: id ?? this.id,
      companyUnitId: companyUnitId ?? this.companyUnitId,
      paymentTermId: paymentTermId ?? this.paymentTermId,
      name: name ?? this.name,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      mediumTerm: mediumTerm ?? this.mediumTerm,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyUnitId': companyUnitId,
      'paymentTermId': paymentTermId,
      'name': name,
      'discountPercentage': discountPercentage,
      'mediumTerm': mediumTerm,
    };
  }

  factory PaymentTerm.fromMap(Map<String, dynamic> map) {
    return PaymentTerm(
      id: map['id'],
      companyUnitId: map['companyUnitId'],
      paymentTermId: map['paymentTermId'],
      name: map['name'],
      discountPercentage: map['discountPercentage'],
      mediumTerm: map['mediumTerm'],
    );
  }

  String toJson() => json.encode(toMap());

  factory PaymentTerm.fromJson(String source) =>
      PaymentTerm.fromMap(json.decode(source));

  @override
  String toString() {
    return 'PaymentTerm(id: $id, companyUnitId: $companyUnitId, paymentTermId: $paymentTermId, name: $name, discountPercentage: $discountPercentage, mediumTerm: $mediumTerm)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PaymentTerm &&
        other.id == id &&
        other.companyUnitId == companyUnitId &&
        other.paymentTermId == paymentTermId &&
        other.name == name &&
        other.discountPercentage == discountPercentage &&
        other.mediumTerm == mediumTerm;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        companyUnitId.hashCode ^
        paymentTermId.hashCode ^
        name.hashCode ^
        discountPercentage.hashCode ^
        mediumTerm.hashCode;
  }
}
