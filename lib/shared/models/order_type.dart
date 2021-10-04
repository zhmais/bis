class OrderType {
  final String label;
  final String value;
  OrderType({
    required this.label,
    required this.value,
  });

  static List<OrderType> types() {
    return [
      OrderType(label: 'Nota Fiscal', value: 'N'),
      OrderType(label: 'Pedido', value: 'P'),
    ];
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is OrderType && other.label == label && other.value == value;
  }

  @override
  int get hashCode => label.hashCode ^ value.hashCode;
}
