import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/extensions/double_extensions.dart';

class OrderService {
  double sumItems(List<OrderItem> items) {
    return items.fold(
        0.0,
        (double previousValue, element) =>
            previousValue +
            (element.salePrice * element.quantity).roundDecimal(4));
  }

  double total(List<OrderItem> items, double discountPercentage) {
    double total = sumItems(items);
    if (discountPercentage > 0) {
      total = total - ((total * discountPercentage) / 100);
    }
    return total;
  }

  double totalTagPrice(List<OrderItem> items) {
    return items.fold(
        0.0,
        (previousValue, element) =>
            previousValue + (element.tagPrice * element.quantity));
  }

  double totalDiscount(List<OrderItem> items) {
    return items.fold(
        0.0,
        (previousValue, element) =>
            previousValue + (element.discountValue * element.quantity));
  }

  String getTextShare(
    Order order,
    List<OrderItem> items,
    Customer customer,
    CompanyUnit companyUnit,
    PriceList priceList,
    PaymentTerm paymentTerm,
  ) {
    var shareText = """BIS - Pedido de Venda
---------------------------------------
Unidade: ${companyUnit.id} - ${companyUnit.fantasyName}
Cliente: ${customer.customerId} - ${customer.fantasyName}
Tabela de Preço: ${priceList.priceListId} - ${priceList.name}
Condição de Pagamento: ${paymentTerm.paymentTermId} - ${paymentTerm.name}
Desconto: ${Utils.decimalFormat(order.discountPercentage, decimals: 2)}%

---------------------------------------
Itens
---------------------------------------

""";

    for (final i in items) {
      shareText += """${i.quantity}x ${i.productId} - ${i.productName}
Marca: ${i.brandName}
Familia: ${i.familyName}

Preço de Tabela:   ${Utils.currencyFormatTwoDigit(i.tagPrice * i.quantity)}
Valor de Desconto: ${Utils.currencyFormatTwoDigit(i.discountValue * i.quantity)}
Preço Liquido:     ${Utils.currencyFormatTwoDigit((i.tagPrice * i.quantity) - (i.discountValue * i.quantity))}

""";

      if (items.last != i) {
        shareText += """---------------------------------------

""";
      }
    }

    shareText += """---------------------------------------
Total
---------------------------------------
Tabela:   ${Utils.currencyFormatTwoDigit(totalTagPrice(items))}
Desconto: ${Utils.currencyFormatTwoDigit(totalDiscount(items))}
Liquido:  ${Utils.currencyFormatTwoDigit(total(items, order.discountPercentage))}
""";

    return shareText;
  }
}
