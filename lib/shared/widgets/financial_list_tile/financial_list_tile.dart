import 'package:bis/apis/app/methods/get_financials.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class FinancialListTile extends StatelessWidget {
  final FinancialResponse order;
  final VoidCallback? onTap;
  const FinancialListTile({Key? key, required this.order, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${order.customerId} - ${order.partnerName}', style: TextStyles.listTitle),
            SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Unidade', style: TextStyles.listLabelBold),
                      Text('${order.companyUnitId} - ${order.companyUnitSocialName}', style: TextStyles.listContent),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Representante', style: TextStyles.listLabelBold),
                      Text('${order.representativeId} - ${order.representativeName}', style: TextStyles.listContent),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        (order.delay ?? 0) >= -2 && (order.delay ?? 0) <= 0 ? 'ALERTA' : ((order.delay ?? 0) >= -2 ? 'EM ATRASO' : ''),
                        style: (order.delay ?? 0) >= -2 && (order.delay ?? 0) <= 0
                            ? TextStyles.listContentLargeWarning
                            : ((order.delay ?? 0) >= -2 ? TextStyles.listContentLargeDanger : TextStyles.listLabelBold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(color: Colors.grey[300], height: 10, thickness: 0.5, indent: 30, endIndent: 30),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Emissão', style: TextStyles.listLabel),
                      Text(order.issueDate == null ? '' : DateFormat('dd-MM-yyyy').format(order.issueDate!), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vencimento', style: TextStyles.listLabel),
                      Text(order.dueDate == null ? '' : DateFormat('dd-MM-yyyy').format(order.dueDate!), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pagamento', style: TextStyles.listLabel),
                      Text(order.paymentDate == null ? '' : DateFormat('dd-MM-yyyy').format(order.paymentDate!), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Atraso', style: TextStyles.listLabel),
                      Text('${order.delay ?? 0}', style: (order.delay ?? 0) >= -2 && (order.delay ?? 0) <= 0 ? TextStyles.listContentLargeWarning : ((order.delay ?? 0) >= -2 ? TextStyles.listContentLargeDanger : TextStyles.listContentLarge)),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Valor', style: TextStyles.listLabel),
                      Text(Utils.currencyFormatTwoDigit(order.orderValue), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Devedor', style: TextStyles.listLabel),
                      Text(Utils.currencyFormatTwoDigit(order.debtorValue), style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nota', style: TextStyles.listLabel),
                      Text('${order.orderId}', style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 15,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Banco', style: TextStyles.listLabel),
                      Text('${order.bankOrder != null ? order.bankOrder.toString().padLeft(3, '0') : ''}', style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Parcela', style: TextStyles.listLabel),
                      Text('${order.portion ?? 'UNC'}', style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 33,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Núm Boleto', style: TextStyles.listLabel),
                      Text('${order.numBankOrder ?? ''}', style: TextStyles.listContentLarge),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Visibility(
              visible: order.digitableLine != null || order.note != null,
              child: Divider(color: Colors.grey[300], height: 10, thickness: 0.5, indent: 30, endIndent: 30),
            ),
            Visibility(
              visible: order.digitableLine != null,
              child: GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: '${order.digitableLine}'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ Linha digitável copiada com sucesso!', textAlign: TextAlign.center),
                    ),
                  );
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Linha Digitável', style: TextStyles.listLabel),
                          SizedBox(
                            width: MediaQuery.of(context).size.width - 20,
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: Text('${order.digitableLine}', style: TextStyles.listContentLarge),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Visibility(
              visible: order.note != null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Observação', style: TextStyles.listLabel),
                        Text('${order.note}', style: TextStyles.listContentLarge),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
