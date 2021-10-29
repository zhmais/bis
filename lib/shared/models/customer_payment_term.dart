import 'dart:convert';

class CustomerPaymentTerm {
  final int representativeId;
  final int customerId;
  final int paymentTermId;
  CustomerPaymentTerm({
    required this.representativeId,
    required this.customerId,
    required this.paymentTermId,
  });

  CustomerPaymentTerm copyWith({
    int? representativeId,
    int? customerId,
    int? paymentTermId,
  }) {
    return CustomerPaymentTerm(
      representativeId: representativeId ?? this.representativeId,
      customerId: customerId ?? this.customerId,
      paymentTermId: paymentTermId ?? this.paymentTermId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'representativeId': representativeId,
      'customerId': customerId,
      'paymentTermId': paymentTermId,
    };
  }

  factory CustomerPaymentTerm.fromMap(Map<String, dynamic> map) {
    return CustomerPaymentTerm(
      representativeId: map['representativeId'],
      customerId: map['customerId'],
      paymentTermId: map['paymentTermId'],
    );
  }

  String toJson() => json.encode(toMap());

  factory CustomerPaymentTerm.fromJson(String source) =>
      CustomerPaymentTerm.fromMap(json.decode(source));

  @override
  String toString() =>
      'CustomerPaymentTerm(representativeId: $representativeId, customerId: $customerId, paymentTermId: $paymentTermId)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CustomerPaymentTerm &&
        other.representativeId == representativeId &&
        other.customerId == customerId &&
        other.paymentTermId == paymentTermId;
  }

  @override
  int get hashCode =>
      representativeId.hashCode ^ customerId.hashCode ^ paymentTermId.hashCode;
}
