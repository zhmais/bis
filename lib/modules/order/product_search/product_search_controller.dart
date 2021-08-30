import 'package:bis/database/repositories/product_repository.dart';
import 'package:bis/shared/models/product.dart';
import 'package:bis/shared/models/product_brand.dart';
import 'package:bis/shared/widgets/order_item_dialog/order_item_dialog.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProductSearchController {
  final queryController = TextEditingController();
  late Map<String, dynamic> arguments;

  List<Product> _products = [];
  List<Product> get products => _products;

  List<ProductBrand> _brands = [];
  List<ProductBrand> get brands => _brands;
  ProductBrand? brand;

  ProductSearchController(Map<String, dynamic> arguments) {
    this.arguments = arguments;
  }

  Future<void> search() async {
    String query = queryController.text;
    _products = await ProductRepository.instance.query(
        companyUnitId: arguments['companyUnitId']!,
        priceListId: arguments['priceListId']!,
        name: query);
  }

  Future<void> select(BuildContext context, Product select) async {
    // openProductSomethingDialog(context, select);
    final arguments = {
      'name': select.name,
      'stock': select.stock,
      'tagPrice': select.tagPrice,
      'totalOrder': this.arguments['totalOrder']
    };

    var result =
        await Navigator.pushNamed(context, '/order_item', arguments: arguments)
            as Map<String, dynamic>?;
    print(result);

    if (result != null) {
      result['productId'] = select.id;
      result['tagPrice'] = select.tagPrice;
      Navigator.pop(context, result);
    }
  }

  // String formatFourDecimalDigit(String value, String decimalSeparator) {
  //   int decimals = (value.length - value.indexOf(decimalSeparator)) - 1;
  //   return NumberFormat.currency(locale: '')

  //   value = value.padRight(4 - decimals, '0');
  //   return value;
  // }

  String formatFourDigit(dynamic value) {
    return NumberFormat.currency(locale: 'pt_BR', name: '', decimalDigits: 4)
        .format(value);
  }

  Future<void> openProductSomethingDialog(
      BuildContext context, Product product) async {
    final precoVendaController = TextEditingController();

    // ####################
    showDialog(
        context: context,
        builder: (_) => OrderItemDialog(
            name: product.name,
            stock: product.stock,
            tagPrice: product.tagPrice));

    // ####################
    // showDialog(
    //   context: context,
    //   builder: (_) => AlertDialog(
    //     shape: RoundedRectangleBorder(
    //         borderRadius: BorderRadius.only(
    //             topLeft: Radius.circular(16),
    //             topRight: Radius.circular(16),
    //             bottomLeft: Radius.circular(4),
    //             bottomRight: Radius.circular(4))),
    //     titlePadding: EdgeInsets.all(0),
    //     title: Container(
    //         decoration: BoxDecoration(
    //             color: AppColors.paoloVeroneseGreen,
    //             borderRadius: BorderRadius.only(
    //                 topLeft: Radius.circular(16),
    //                 topRight: Radius.circular(16))),
    //         child: Padding(
    //           padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
    //           child: Text(
    //             product.name,
    //             style: TextStyles.dialogTitleBackgroundDense,
    //           ),
    //         )),
    //     content: SingleChildScrollView(
    //       child: Container(
    //         width: MediaQuery.of(context).size.width,
    //         child: Column(
    //           mainAxisSize: MainAxisSize.min,
    //           crossAxisAlignment: CrossAxisAlignment.start,
    //           children: [
    //             Row(
    //               children: [
    //                 Expanded(
    //                   child: TextField(
    //                     controller: TextEditingController()
    //                       ..text = '${product.stock}',
    //                     style: TextStyles.input,
    //                     enabled: false,
    //                     decoration: InputDecoration(
    //                         labelText: 'Estoque',
    //                         border: OutlineInputBorder(),
    //                         filled: true),
    //                   ),
    //                 ),
    //                 SizedBox(width: 8),
    //                 Expanded(
    //                   child: TextField(
    //                     style: TextStyles.input,
    //                     decoration: InputDecoration(
    //                         labelText: 'Quantidade',
    //                         floatingLabelBehavior: FloatingLabelBehavior.always,
    //                         border: OutlineInputBorder()),
    //                   ),
    //                 ),
    //               ],
    //             ),
    //             SizedBox(height: 16),
    //             Divider(
    //               height: 1,
    //               thickness: 1,
    //               color: AppColors.stroke,
    //             ),
    //             SizedBox(height: 16),
    //             TextField(
    //               controller: TextEditingController()
    //                 ..text = formatFourDigit(product.tagPrice),
    //               style: TextStyles.input,
    //               textAlign: TextAlign.end,
    //               enabled: false,
    //               decoration: InputDecoration(
    //                   labelText: 'Preço de Tabela',
    //                   floatingLabelBehavior: FloatingLabelBehavior.always,
    //                   prefixText: 'R\$',
    //                   border: OutlineInputBorder(),
    //                   filled: true),
    //             ),
    //             SizedBox(height: 16),
    //             TextFormField(
    //               controller: precoVendaController
    //                 ..text = formatFourDigit(product.tagPrice),
    //               style: TextStyles.input,
    //               textAlign: TextAlign.end,
    //               inputFormatters: [
    //                 CurrencyTextInputFormatter(
    //                     locale: 'pt_BR', name: '', decimalDigits: 4)
    //               ],
    //               decoration: InputDecoration(
    //                   labelText: 'Preço de Venda',
    //                   floatingLabelBehavior: FloatingLabelBehavior.always,
    //                   prefixText: 'R\$',
    //                   border: OutlineInputBorder()),
    //               onChanged: (value) {},
    //             ),
    //             SizedBox(height: 16),
    //             Row(
    //               children: [
    //                 Expanded(
    //                   child: TextField(
    //                     style: TextStyles.input,
    //                     textAlign: TextAlign.end,
    //                     inputFormatters: [
    //                       CurrencyTextInputFormatter(
    //                           locale: 'pt_BR', name: '', decimalDigits: 2)
    //                     ],
    //                     decoration: InputDecoration(
    //                         labelText: 'Desconto (%)',
    //                         floatingLabelBehavior: FloatingLabelBehavior.always,
    //                         border: OutlineInputBorder()),
    //                   ),
    //                 ),
    //                 SizedBox(width: 8),
    //                 Expanded(
    //                   child: TextField(
    //                     style: TextStyles.input,
    //                     textAlign: TextAlign.end,
    //                     inputFormatters: [
    //                       CurrencyTextInputFormatter(
    //                           locale: 'pt_BR', name: '', decimalDigits: 4)
    //                     ],
    //                     decoration: InputDecoration(
    //                         labelText: 'Desconto (R\$)',
    //                         floatingLabelBehavior: FloatingLabelBehavior.always,
    //                         border: OutlineInputBorder()),
    //                   ),
    //                 ),
    //               ],
    //             ),
    //             SizedBox(height: 16),
    //             Align(
    //               alignment: Alignment.bottomRight,
    //               child: Text(
    //                 'R\$ 0,00',
    //                 style: TextStyles.inputTitleLarge,
    //               ),
    //             ),
    //             Divider(
    //               height: 2,
    //               thickness: 2,
    //               color: AppColors.stroke,
    //             ),
    //           ],
    //         ),
    //       ),
    //     ),
    //     actions: [
    //       TextButton(
    //           onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
    //       TextButton(onPressed: () {}, child: Text('Adicionar'))
    //     ],
    //   ),
    // );
  }
}
