import 'package:universal_io/io.dart';

import 'package:bis/database/repositories/company_unit_repository.dart';
import 'package:bis/database/repositories/customer_repository.dart';
import 'package:bis/database/repositories/payment_term_repository.dart';
import 'package:bis/database/repositories/price_list_repository.dart';
import 'package:bis/modules/company_unit_search/company_unit_search_arguments.dart';
import 'package:bis/modules/customer_search/customer_search_arguments.dart';
import 'package:bis/modules/payment_term_search/payment_term_search_arguments.dart';
import 'package:bis/shared/models/company_unit.dart';
import 'package:bis/shared/models/customer.dart';
import 'package:bis/shared/models/order.dart';
import 'package:bis/shared/models/order_item.dart';
import 'package:bis/shared/models/order_type.dart';
import 'package:bis/shared/models/payment_term.dart';
import 'package:bis/shared/models/price_list.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/extensions/double_extensions.dart';
import 'package:bis/shared/widgets/copy_type_dialog/copy_type_dialog.dart';
import 'package:bis/shared/widgets/share_type_dialog/share_type_dialog.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class OrderService {
  double totalGrossValue(List<OrderItem> items) {
    return items.fold(0.0, (double previousValue, element) => previousValue + (element.tagPrice * element.quantity).roundDecimal(4));
  }

  double totalItems(List<OrderItem> items) {
    return items.fold(0.0, (double previousValue, element) => previousValue + (element.salePrice * element.quantity).roundDecimal(4));
  }

  double total(List<OrderItem> items, double discountPercentage) {
    double total = totalItems(items);
    if (discountPercentage > 0) total = total - ((total * discountPercentage) / 100);
    return total;
  }

  double totalTagPrice(List<OrderItem> items) {
    return items.fold(0.0, (previousValue, element) => previousValue + (element.tagPrice * element.quantity));
  }

  double totalDiscount(List<OrderItem> items, double discountPercentage) {
    return totalTagPrice(items) - total(items, discountPercentage);
  }

  double totalDiscountPercent(List<OrderItem> items, double discountPercentage) {
    double totalDiscount = totalTagPrice(items) - total(items, discountPercentage);
    return totalDiscount / totalTagPrice(items) * 100;
  }

  double totalDiscountItems(List<OrderItem> items) {
    return items.fold(0.0, (previousValue, element) => previousValue + (element.discountValue * element.quantity));
  }

  double orderDiscount(Order order, List<OrderItem> items) {
    if (order.discountPercentage == 0.0) return 0.0;
    final totalItems = this.totalItems(items);
    return totalItems * (order.discountPercentage / 100);
  }

  Future<void> copy(BuildContext context, Order order, List<OrderItem> items) async {
    final choice = await CopyTypeDialog.show(context) as String;

    if (choice == 'CAB') {
      await goCopyAll(context, order, items);
    } else if (choice == 'INT') {
      await goCopyItems(context, order, items);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> goCopyItems(BuildContext context, Order order, List<OrderItem> items) async {
    if (Settings.instance.isSingleCompany) {
      final companyUnit = await CompanyUnitRepository.instance.getSingle();
      Navigator.pushNamedAndRemoveUntil(context, '/search_customer', ModalRoute.withName('/orders'), arguments: CustomerSearchArguments(onSelectPushToRoute: '/search_order_type', companyUnit: companyUnit, items: items, showAddButton: false));
    } else {
      Navigator.pushNamedAndRemoveUntil(context, '/search_company_unit', ModalRoute.withName('/orders'), arguments: CompanyUnitSearchArguments(onSelectPushToRoute: '/search_customer', items: items));
    }
  }

  Future<void> goCopyAll(BuildContext context, Order order, List<OrderItem> items) async {
    final _companyUnit = await CompanyUnitRepository.instance.findById(order.companyUnitId);
    final _orderType = OrderType.find(order.type ?? '');
    final _customer = await CustomerRepository.instance.findByCustomerId(order.customerId);
    final _priceList = await PriceListRepository.instance.findByPriceListId(order.companyUnitId, int.parse(order.priceListCode ?? '0'));
    final _paymentTerm = await PaymentTermRepository.instance.findByPaymentTermId(order.companyUnitId, order.paymentTermId);

    PaymentTermSearchArguments arguments = new PaymentTermSearchArguments(
      onSelectPushToRoute: '/copy',
      companyUnit: _companyUnit,
      customer: _customer,
      priceList: _priceList,
      paymentTerm: _paymentTerm,
      orderType: _orderType,
      items: items,
    );

    Navigator.pushNamedAndRemoveUntil(context, '/payment_term_search', ModalRoute.withName('/orders'), arguments: arguments);
  }

  Future<void> share(BuildContext context, Order order, List<OrderItem> items, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm, {String? shareType}) async {
    if (shareType == null) shareType = Settings.instance.orderShareOption;
    switch (shareType) {
      case 'TXT':
        await shareAsText(order, items, customer, companyUnit, priceList, paymentTerm);
        break;
      case 'PDF':
        await shareAsPdf(order, items, customer, companyUnit, priceList, paymentTerm);
        break;
      default:
        final choice = await ShareTypeDialog.show(context) as String;
        await share(context, order, items, customer, companyUnit, priceList, paymentTerm, shareType: choice);
        break;
    }
  }

  Future<void> shareAsText(Order order, List<OrderItem> items, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) async {
    await Share.share(getTextShare(order, items, customer, companyUnit, priceList, paymentTerm));
  }

  Future<void> shareAsPdf(Order order, List<OrderItem> items, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) async {
    File file = await getPdfShare(order, items, customer, companyUnit, priceList, paymentTerm);
    List<XFile> files = [XFile(file.path)];
    await Share.shareXFiles(files);
    //await file.delete();
  }

  String getTextShare(Order order, List<OrderItem> items, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) {
    var shareText = """BIS - ${order.type == 'V' ? 'Pedido de Venda' : (order.type == 'B' ? 'Bonificação' : 'Orçamento')}    *${order.id}*
---------------------------------------------------
```Unidade.....: ${companyUnit.id} - ${companyUnit.fantasyName}

Ped.Cliente.: ${order.customerOrderId}

Cliente.....: ${customer.customerId} - ${customer.displayName}

Tabela Preço: ${priceList.priceListId} - ${priceList.name}

Cond. Pagto.: ${paymentTerm.paymentTermId} - ${paymentTerm.name} ${Utils.decimalFormat(paymentTerm.discountPercentage, decimals: 2)}%

Desconto....: ${Utils.decimalFormat(order.discountPercentage, decimals: 2)}%```

---------------------------------------------------
Observação Nota
---------------------------------------------------
${order.noteInvoice ?? '-'}

---------------------------------------------------
Observação
---------------------------------------------------
${order.note ?? '-'}

---------------------------------------------------
Itens
---------------------------------------------------
""";

    for (final i in items) {
      shareText += """${i.quantity}x ${i.productId} - ${i.productName}

```Marca...: ${i.brandName}
Familia.: ${i.familyName}```

```Pr.Tab..: ${Utils.currencyFormatTwoDigit(i.tagPrice * i.quantity)}
Vr.Desc.: ${Utils.currencyFormatTwoDigit(i.discountValue * i.quantity)}
Pr.Liq..: ${Utils.currencyFormatTwoDigit((i.tagPrice * i.quantity) - (i.discountValue * i.quantity))}```

""";

      if (items.last != i) {
        shareText += """---------------------------------------------------

""";
      }
    }

    shareText += """---------------------------------------------------
*Total*
---------------------------------------------------
```
Tab.Bruto..: ${Utils.currencyFormatTwoDigit(totalGrossValue(items))}
Desc.Itens.: ${(Utils.currencyFormatTwoDigit(totalDiscountItems(items)))}
Desc.Pedido: (${Utils.decimalFormat(order.discountPercentage, decimals: 2)}%) ${Utils.currencyFormatTwoDigit(orderDiscount(order, items))}```
---------------------------------------------------
= ${Utils.currencyFormatTwoDigit(total(items, order.discountPercentage))}
""";

    return shareText;
  }

  Future<File> getPdfShare(Order order, List<OrderItem> items, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        orientation: pw.PageOrientation.landscape,
        footer: _buildFooter,
        build: (context) => [
          _contentHeader(context, order, customer, companyUnit, priceList, paymentTerm),
          pw.SizedBox(height: 16),
          _contentProducts(context, order, items),
          pw.SizedBox(height: 16),
          _contentTotals(context, order, items),
        ],
      ),
    );
    pdf.document.pdfPageList.pages.forEach((page) => page.rotate = PdfPageRotation.rotate270);

    final output = await getTemporaryDirectory();
    final file = File(join(output.path, 'bis_${order.type == 'V' ? 'pedido_venda' : (order.type == 'B' ? 'bonificacao' : 'orcamento')}_${order.id.toString().padLeft(8, '0')}${DateTime.now().millisecondsSinceEpoch}.pdf'));
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  pw.Widget _contentHeader(pw.Context context, Order order, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(
                'BIS - ${order.type == 'V' ? 'Pedido de Venda' : (order.type == 'B' ? 'Bonificação' : 'Orçamento')}',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                '${order.id}',
                textAlign: pw.TextAlign.right,
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        pw.Divider(height: 0.5),
        pw.SizedBox(height: 16),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Unidade',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: _pdfBaseColor,
                    ),
                  ),
                  pw.Text(
                    '${companyUnit.id} - ${companyUnit.fantasyName}',
                    style: pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Pedido Cliente',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: _pdfBaseColor,
                    ),
                  ),
                  pw.Text(
                    '${order.customerOrderId}',
                    style: pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Cliente',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: _pdfBaseColor,
                    ),
                  ),
                  pw.Text(
                    '${customer.customerId} - ${customer.displayName}',
                    style: pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Tabela de Preço',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: _pdfBaseColor,
                    ),
                  ),
                  pw.Text(
                    '${priceList.priceListId} - ${priceList.name}',
                    style: pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Condição de Pagamento',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: _pdfBaseColor,
                    ),
                  ),
                  pw.Text(
                    '${paymentTerm.paymentTermId} ${paymentTerm.name} ${Utils.decimalFormat(paymentTerm.discountPercentage, decimals: 2)}%',
                    style: pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _contentProducts(pw.Context context, Order order, List<OrderItem> items) {
    const tableHeaders = [
      'Produtos',
      'Marca',
      'Família',
      'Qtd',
      'Preço Tabela',
      'Desconto',
      'Preço Liquido',
    ];

    return pw.TableHelper.fromTextArray(
      border: null,
      cellAlignment: pw.Alignment.centerLeft,
      headerDecoration: pw.BoxDecoration(
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
        color: _pdfBaseColor,
      ),
      headerHeight: 25,
      cellHeight: 40,
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.centerRight,
        4: pw.Alignment.centerRight,
        5: pw.Alignment.centerRight,
        6: pw.Alignment.centerRight,
      },
      headerStyle: pw.TextStyle(
        color: PdfColors.white,
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
      ),
      cellStyle: const pw.TextStyle(fontSize: 10),
      rowDecoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(
            color: _pdfAccentColor,
            width: .5,
          ),
        ),
      ),
      headers: List<String>.generate(
        tableHeaders.length,
        (col) => tableHeaders[col],
      ),
      data: List<List<String>>.generate(items.length, (row) => List<String>.generate(tableHeaders.length, (col) => getCellValue(col, items[row]))),
    );
  }

  String getCellValue(int index, OrderItem item) {
    switch (index) {
      case 0:
        return '${item.productId} - ${item.productName}';
      case 1:
        return item.brandName;
      case 2:
        return item.familyName;
      case 3:
        return Utils.decimalFormat(item.quantity, decimals: Settings.instance.quantityDecimals);
      case 4:
        return Utils.currencyFormatTwoDigit(item.tagPrice * item.quantity);
      case 5:
        return Utils.currencyFormatTwoDigit(item.discountValue * item.quantity);
      case 6:
        return Utils.currencyFormatTwoDigit(item.salePrice * item.quantity);
      default:
        return '';
    }
  }

  pw.Widget _contentTotals(pw.Context context, Order order, List<OrderItem> items) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 2,
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.start,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text(
                  'Observação Nota',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Text(
                order.noteInvoice ?? '',
                style: const pw.TextStyle(
                  fontSize: 10,
                  lineSpacing: 5,
                  // color: _darkColor,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(width: 2),
        pw.Expanded(
          flex: 2,
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.start,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text(
                  'Observação',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Text(
                order.note ?? '',
                style: const pw.TextStyle(
                  fontSize: 10,
                  lineSpacing: 5,
                  // color: _darkColor,
                ),
              ),
            ],
          ),
        ),
        pw.Expanded(
          flex: 1,
          child: pw.DefaultTextStyle(
            style: const pw.TextStyle(
              fontSize: 10,
              // color: _darkColor,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Total bruto:'),
                    pw.Text(Utils.currencyFormatTwoDigit(totalGrossValue(items))),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Desconto sobre itens:'),
                    pw.Text(Utils.currencyFormatTwoDigit(totalDiscountItems(items))),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [pw.Text('Desconto no pedido:'), pw.Text('${Utils.currencyFormatTwoDigit(orderDiscount(order, items))}')],
                ),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [pw.Text('Percentual desconto:'), pw.Text('${Utils.decimalFormat(order.discountPercentage, decimals: 2)}%')],
                ),
                pw.Divider(color: _pdfAccentColor),
                pw.DefaultTextStyle(
                  style: pw.TextStyle(
                    // color: baseColor,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Total:'),
                      pw.Text(Utils.currencyFormatTwoDigit(total(items, order.discountPercentage))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      width: double.maxFinite,
      child: pw.Text(
        DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now()),
        textAlign: pw.TextAlign.right,
        style: const pw.TextStyle(fontSize: 8),
      ),
    );
  }

  final _pdfBaseColor = PdfColor.fromHex('#26977B');
  final _pdfAccentColor = PdfColor.fromHex('#44CCAA');
}
