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
import 'package:bis/shared/services/byte_download_stub.dart'
    if (dart.library.html) 'package:bis/shared/services/byte_download_web.dart';
import 'package:bis/shared/utils.dart';
import 'package:bis/extensions/double_extensions.dart';
import 'package:bis/shared/widgets/alert_dialog/alert_dialog_widget.dart';
import 'package:bis/shared/widgets/copy_type_dialog/copy_type_dialog.dart';
import 'package:bis/shared/widgets/share_type_dialog/share_type_dialog.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class OrderService {
  static pw.Font? _pdfFontRegular;
  static pw.Font? _pdfFontBold;

  /// Helvetica do pdf não tem Unicode (acentos pt-BR). Usa Noto Sans dos assets.
  Future<void> _ensurePdfFonts() async {
    if (_pdfFontRegular != null && _pdfFontBold != null) return;
    final regular = await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
    final bold = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
    _pdfFontRegular = pw.Font.ttf(regular);
    _pdfFontBold = pw.Font.ttf(bold);
  }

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
    try {
      final type = (shareType ?? Settings.instance.orderShareOption).trim().toUpperCase();
      switch (type) {
        case 'TXT':
          await shareAsText(context, order, items, customer, companyUnit, priceList, paymentTerm);
          break;
        case 'PDF':
          await shareAsPdf(context, order, items, customer, companyUnit, priceList, paymentTerm);
          break;
        default:
          final choice = await ShareTypeDialog.show(context);
          if (choice == null || !context.mounted) return;
          await share(context, order, items, customer, companyUnit, priceList, paymentTerm, shareType: choice);
          break;
      }
    } catch (error, stackTrace) {
      debugPrint('Falha ao compartilhar pedido: $error\n$stackTrace');
      if (!context.mounted) return;
      await AlertDialogWidget.show(
        context: context,
        title: '📤 Compartilhar',
        message: 'Não foi possível compartilhar este pedido.',
        positiveActionLabel: '✅ OK',
        positiveAction: () => Navigator.of(context, rootNavigator: true).pop(),
      );
    }
  }

  Future<void> shareAsText(BuildContext context, Order order, List<OrderItem> items, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) async {
    final text = getTextShare(order, items, customer, companyUnit, priceList, paymentTerm);
    // No Windows o texto inteiro vira o título da janela nativa e ela não abre.
    // No navegador a API de compartilhar recusa o texto ou termina sem mostrar nada.
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) {
      if (!context.mounted) return;
      await _offerCopiedText(context, text);
      return;
    }
    try {
      await Share.share(text);
    } catch (error, stackTrace) {
      debugPrint('Compartilhamento de texto indisponível: $error\n$stackTrace');
      if (!context.mounted) return;
      await _offerCopiedText(context, text);
    }
  }

  Future<void> shareAsPdf(BuildContext context, Order order, List<OrderItem> items, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) async {
    final bytes = await _pdfBytes(order, items, customer, companyUnit, priceList, paymentTerm);
    final filename = _pdfFileName(order);

    if (kIsWeb) {
      final shared = await _trySharePdf(bytes, filename);
      if (shared || !context.mounted) return;
      downloadBytes(bytes, filename, 'application/pdf');
      await AlertDialogWidget.show(
        context: context,
        title: '📤 Compartilhar',
        message: 'O PDF foi baixado. Você pode enviá-lo pelo WhatsApp ou e-mail.',
        positiveActionLabel: '✅ OK',
        positiveAction: () => Navigator.of(context, rootNavigator: true).pop(),
      );
      return;
    }

    final output = await getTemporaryDirectory();
    final file = File(join(output.path, filename));
    await file.writeAsBytes(bytes);
    try {
      await Share.shareXFiles([
        XFile(file.path, mimeType: 'application/pdf', name: filename),
      ]);
    } catch (error, stackTrace) {
      debugPrint('Compartilhamento de PDF indisponível: $error\n$stackTrace');
      if (!context.mounted) return;
      await AlertDialogWidget.show(
        context: context,
        title: '📤 Compartilhar',
        message: 'Não foi possível abrir o compartilhamento. O PDF foi salvo em:\n${file.path}',
        positiveActionLabel: '✅ OK',
        positiveAction: () => Navigator.of(context, rootNavigator: true).pop(),
      );
    }
  }

  Future<bool> _trySharePdf(Uint8List bytes, String filename) async {
    final previous = Share.downloadFallbackEnabled;
    Share.downloadFallbackEnabled = false;
    try {
      await Share.shareXFiles([
        XFile.fromData(bytes, mimeType: 'application/pdf', name: filename),
      ]);
      return true;
    } catch (error, stackTrace) {
      debugPrint('Compartilhamento de PDF indisponível: $error\n$stackTrace');
      return false;
    } finally {
      Share.downloadFallbackEnabled = previous;
    }
  }

  Future<void> _offerCopiedText(BuildContext context, String text) async {
    var copied = false;
    try {
      await Clipboard.setData(ClipboardData(text: text));
      copied = true;
    } catch (error, stackTrace) {
      debugPrint('Não foi possível copiar o texto: $error\n$stackTrace');
    }
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        final maxDialogWidth = MediaQuery.sizeOf(dialogContext).width - 48;
        return AlertDialog(
          title: const Text('📤 Compartilhar'),
          content: SizedBox(
            width: maxDialogWidth.clamp(280.0, 480.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  copied ? 'O texto foi copiado. Cole no WhatsApp ou em outro aplicativo.' : 'Selecione o texto abaixo ou use Copiar para enviar no WhatsApp.',
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: SingleChildScrollView(
                    child: SelectableText(text),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Clipboard.setData(ClipboardData(text: text)),
              child: const Text('Copiar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('✅ OK'),
            ),
          ],
        );
      },
    );
  }

  String _pdfFileName(Order order) {
    final kind = order.type == 'V' ? 'pedido_venda' : (order.type == 'B' ? 'bonificacao' : 'orcamento');
    final id = (order.id ?? 0).toString().padLeft(8, '0');
    return 'bis_${kind}_$id${DateTime.now().millisecondsSinceEpoch}.pdf';
  }

  String getTextShare(Order order, List<OrderItem> items, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) {
    final customerDocument = _formatCustomerDocument(customer);
    final customerPhone = _formatCustomerPhone(customer);
    final customerAddress = _formatCustomerAddress(customer);

    var shareText = """BIS - ${order.type == 'V' ? 'Pedido de Venda' : (order.type == 'B' ? 'Bonificação' : 'Orçamento')}    *${order.id}*
---------------------------------------------------
```Unidade.....: ${companyUnit.id} - ${companyUnit.fantasyName}

Ped.Cliente.: ${order.customerOrderId ?? '-'}

Cliente.....: ${customer.customerId} - ${customer.displayName}
CNPJ/CPF....: ${customerDocument}
IE..........: ${_orDash(customer.estateRegistration)}
Telefone....: ${customerPhone}
E-mail......: ${_orDash(customer.email)}
Endereço....: ${customerAddress}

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
      final unitNet = i.tagPrice - i.discountValue;
      final lineTotal = (i.salePrice * i.quantity).roundDecimal(4);
      shareText += """${Utils.decimalFormat(i.quantity, decimals: Settings.instance.quantityDecimals)}x ${i.productId} - ${i.productName}

```Marca...: ${i.brandName}
Familia.: ${i.familyName}```

```Pr.Unit.: ${Utils.currencyFormatTwoDigit(i.tagPrice)}
Desc....: ${Utils.currencyFormatTwoDigit(i.discountValue)}
Pr.Liq..: ${Utils.currencyFormatTwoDigit(unitNet)}
Total...: ${Utils.currencyFormatTwoDigit(lineTotal)}```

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

  Future<Uint8List> _pdfBytes(Order order, List<OrderItem> items, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) async {
    await _ensurePdfFonts();
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        orientation: pw.PageOrientation.landscape,
        theme: pw.ThemeData.withFont(
          base: _pdfFontRegular!,
          bold: _pdfFontBold!,
        ),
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

    return pdf.save();
  }

  pw.Widget _pdfLabeledValue(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
            color: _pdfBaseColor,
          ),
        ),
        pw.Text(
          value,
          style: const pw.TextStyle(fontSize: 10),
        ),
      ],
    );
  }

  pw.Widget _contentHeader(pw.Context context, Order order, Customer customer, CompanyUnit companyUnit, PriceList priceList, PaymentTerm paymentTerm) {
    final fantasy = customer.fantasyName.trim();
    final social = customer.socialName.trim();
    final showFantasy = fantasy.isNotEmpty && fantasy.toUpperCase() != social.toUpperCase();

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
        pw.SizedBox(height: 12),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: _pdfLabeledValue('Unidade', '${companyUnit.id} - ${companyUnit.fantasyName}'),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: _pdfLabeledValue('Pedido Cliente', _orDash(order.customerOrderId)),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: _pdfLabeledValue('Tabela de Preço', '${priceList.priceListId} - ${priceList.name}'),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: _pdfLabeledValue(
                'Condição de Pagamento',
                '${paymentTerm.paymentTermId} ${paymentTerm.name} ${Utils.decimalFormat(paymentTerm.discountPercentage, decimals: 2)}%',
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Text(
          'Cliente',
          style: pw.TextStyle(
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
            color: _pdfBaseColor,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              flex: 2,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '${customer.customerId} - ${customer.displayName}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  if (showFantasy)
                    pw.Text(
                      fantasy,
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                ],
              ),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: _pdfLabeledValue('CNPJ/CPF', _formatCustomerDocument(customer)),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: _pdfLabeledValue('IE', _orDash(customer.estateRegistration)),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: _pdfLabeledValue('Telefone', _formatCustomerPhone(customer)),
            ),
            pw.SizedBox(width: 2),
            pw.Expanded(
              child: _pdfLabeledValue('E-mail', _orDash(customer.email)),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        _pdfLabeledValue('Endereço', _formatCustomerAddress(customer)),
      ],
    );
  }

  pw.Widget _contentProducts(pw.Context context, Order order, List<OrderItem> items) {
    const tableHeaders = [
      'Produtos',
      'Marca',
      'Família',
      'Qtd',
      'Preço Unit.',
      'Desconto',
      'Preço Líq.',
      'Total',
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
        7: pw.Alignment.centerRight,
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
        return Utils.currencyFormatTwoDigit(item.tagPrice);
      case 5:
        return Utils.currencyFormatTwoDigit(item.discountValue);
      case 6:
        return Utils.currencyFormatTwoDigit(item.tagPrice - item.discountValue);
      case 7:
        return Utils.currencyFormatTwoDigit((item.salePrice * item.quantity).roundDecimal(4));
      default:
        return '';
    }
  }

  String _orDash(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? '-' : text;
  }

  String _formatCustomerDocument(Customer customer) {
    final raw = (customer.document ?? '').replaceAll(RegExp(r'\D'), '');
    if (raw.length == 14 && UtilBrasilFields.isCNPJValido(raw)) {
      return UtilBrasilFields.obterCnpj(raw);
    }
    if (raw.length == 11 && UtilBrasilFields.isCPFValido(raw)) {
      return UtilBrasilFields.obterCpf(raw);
    }
    return _orDash(customer.document);
  }

  String _formatCustomerPhone(Customer customer) {
    final raw = (customer.phone ?? '').replaceAll(RegExp(r'\D'), '');
    if (raw.isEmpty) return '-';
    try {
      return UtilBrasilFields.obterTelefone(raw, ddd: true, mascara: true);
    } catch (_) {
      return _orDash(customer.phone);
    }
  }

  String _formatCustomerAddress(Customer customer) {
    final parts = <String>[];
    final street = customer.address.trim();
    final number = (customer.addressNumber ?? '').trim();
    final complement = (customer.addressComplement ?? '').trim();
    final neighborhood = customer.neighborhood.trim();
    final cityUf = '${customer.cityName.trim()} / ${customer.uf.trim()}'.trim();
    final zipRaw = (customer.zipCode ?? '').replaceAll(RegExp(r'\D'), '');

    if (street.isNotEmpty || number.isNotEmpty) {
      parts.add([street, number].where((e) => e.isNotEmpty).join(', '));
    }
    if (complement.isNotEmpty) parts.add(complement);
    if (neighborhood.isNotEmpty) parts.add(neighborhood);
    if (cityUf != '/') parts.add(cityUf);
    if (zipRaw.isNotEmpty) {
      try {
        parts.add('CEP ${UtilBrasilFields.obterCep(zipRaw)}');
      } catch (_) {
        parts.add('CEP $zipRaw');
      }
    }

    return parts.isEmpty ? '-' : parts.join(' - ');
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
