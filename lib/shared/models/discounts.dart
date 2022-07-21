import 'dart:convert';

class Discounts {
  final double? minValue;
  final double? maxValue;
  final double? percDesc;

  Discounts({
    this.minValue,
    this.maxValue,
    this.percDesc,
  });

  Discounts copyWith({
    double? minValue,
    double? maxValue,
    double? percDesc,
  }) {
    return Discounts(
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
      percDesc: percDesc ?? this.percDesc,
    );
  }

  factory Discounts.clearFrom(Discounts discounts) {
    return Discounts(minValue: discounts.minValue, maxValue: discounts.maxValue, percDesc: discounts.percDesc);
  }

  Map<String, dynamic> toMap() {
    return {
      'minValue': minValue,
      'maxValue': maxValue,
      'percDesc': percDesc,
    };
  }

  factory Discounts.fromMap(Map<String, dynamic> map) {
    return Discounts(
      minValue: map['minValue'],
      maxValue: map['maxValue'],
      percDesc: map['percDesc'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Discounts.fromJson(String source) => Discounts.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Discounts(minValue: $minValue, maxValue: $maxValue, percDesc: $percDesc)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Discounts && other.minValue == minValue && other.maxValue == maxValue && other.percDesc == percDesc;
  }

  @override
  int get hashCode {
    return minValue.hashCode ^ maxValue.hashCode ^ percDesc.hashCode;
  }
}
