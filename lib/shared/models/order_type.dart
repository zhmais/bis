class OrderType {
  final String label;
  final String value;
  OrderType({
    required this.label,
    required this.value,
  });

  static List<OrderType> types(String type) {
    //Tipos de moviemnto, C-Consulta, P-Pedidos, T-Troca
    if (type == 'C') {
      return [
        OrderType(label: 'NOTA FISCAL', value: 'N'),
        OrderType(label: 'PEDIDO', value: 'P'),
      ];
    } else if (type == 'P') {
      return [
        OrderType(label: 'VENDA', value: 'V'),
        OrderType(label: 'BONIFICAÇÃO', value: 'B'),
        OrderType(label: 'ORÇAMENTO', value: 'O'),
      ];
    } else if (type == 'T') {
      return [
        OrderType(label: 'VENDA', value: 'V'),
        OrderType(label: 'ORÇAMENTO', value: 'O'),
      ];
    } else {
      return [];
    }
  }

  static OrderType find(String type) {
    if (type == 'V') {
      return OrderType(label: 'VENDA', value: 'V');
    } else if (type == 'B') {
      return OrderType(label: 'BONIFICAÇÃO', value: 'B');
    } else if (type == 'O') {
      return OrderType(label: 'ORÇAMENTO', value: 'O');
    } else {
      return OrderType(label: '', value: '');
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is OrderType && other.label == label && other.value == value;
  }

  @override
  int get hashCode => label.hashCode ^ value.hashCode;
}
