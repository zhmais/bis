import 'dart:convert';

class CustomerPriceList {
  int companyUnitId;
  int representativeId;
  int customerId;
  int code;
  CustomerPriceList({
    required this.companyUnitId,
    required this.representativeId,
    required this.customerId,
    required this.code,
  });

  CustomerPriceList copyWith({
    int? companyUnitId,
    int? representativeId,
    int? customerId,
    int? code,
  }) {
    return CustomerPriceList(
      companyUnitId: companyUnitId ?? this.companyUnitId,
      representativeId: representativeId ?? this.representativeId,
      customerId: customerId ?? this.customerId,
      code: code ?? this.code,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyUnitId': companyUnitId,
      'representativeId': representativeId,
      'customerId': customerId,
      'code': code,
    };
  }

  factory CustomerPriceList.fromMap(Map<String, dynamic> map) {
    return CustomerPriceList(
      companyUnitId: map['companyUnitId'],
      representativeId: map['representativeId'],
      customerId: map['customerId'],
      code: map['code'],
    );
  }

  String toJson() => json.encode(toMap());

  factory CustomerPriceList.fromJson(String source) =>
      CustomerPriceList.fromMap(json.decode(source));

  @override
  String toString() {
    return 'CustomerPriceList(companyUnitId: $companyUnitId, representativeId: $representativeId, customerId: $customerId, code: $code)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CustomerPriceList &&
        other.companyUnitId == companyUnitId &&
        other.representativeId == representativeId &&
        other.customerId == customerId &&
        other.code == code;
  }

  @override
  int get hashCode {
    return companyUnitId.hashCode ^
        representativeId.hashCode ^
        customerId.hashCode ^
        code.hashCode;
  }
}
