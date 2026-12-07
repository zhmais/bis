import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/material.dart';

/// Faixa de três totais na mesma linha, mesmo com valores grandes.
///
/// Cada coluna ocupa 1/3 da largura; o valor é reduzido com [FittedBox]
/// (scaleDown) para nunca estourar a linha.
class SummaryTotalsBar extends StatelessWidget {
  final String leftLabel;
  final String leftValue;
  final String middleLabel;
  final String middleValue;
  final String rightLabel;
  final String rightValue;
  final EdgeInsetsGeometry padding;
  final Alignment leftAlignment;
  final Alignment middleAlignment;
  final Alignment rightAlignment;

  const SummaryTotalsBar({
    Key? key,
    required this.leftLabel,
    required this.leftValue,
    required this.middleLabel,
    required this.middleValue,
    required this.rightLabel,
    required this.rightValue,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    this.leftAlignment = Alignment.centerLeft,
    this.middleAlignment = Alignment.center,
    this.rightAlignment = Alignment.centerRight,
  }) : super(key: key);

  factory SummaryTotalsBar.order({
    Key? key,
    required double totalTagPrice,
    required double totalDiscount,
    required double total,
    EdgeInsetsGeometry padding =
        const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
  }) {
    return SummaryTotalsBar(
      key: key,
      leftLabel: 'Total Tabela',
      leftValue: Utils.currencyFormatTwoDigit(totalTagPrice),
      middleLabel: 'Total Desconto',
      middleValue: Utils.currencyFormatTwoDigit(totalDiscount),
      rightLabel: 'Total Liquido',
      rightValue: Utils.currencyFormatTwoDigit(total),
      padding: padding,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppMaterialColors.paoloVeroneseGreen[50]!,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(
              child: _TotalsColumn(
                label: leftLabel,
                value: leftValue,
                alignment: leftAlignment,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _TotalsColumn(
                label: middleLabel,
                value: middleValue,
                alignment: middleAlignment,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _TotalsColumn(
                label: rightLabel,
                value: rightValue,
                alignment: rightAlignment,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalsColumn extends StatelessWidget {
  final String label;
  final String value;
  final Alignment alignment;

  const _TotalsColumn({
    required this.label,
    required this.value,
    required this.alignment,
  });

  TextAlign get _textAlign {
    if (alignment == Alignment.centerRight ||
        alignment == Alignment.topRight ||
        alignment == Alignment.bottomRight) {
      return TextAlign.right;
    }
    if (alignment == Alignment.center ||
        alignment == Alignment.topCenter ||
        alignment == Alignment.bottomCenter) {
      return TextAlign.center;
    }
    return TextAlign.left;
  }

  @override
  Widget build(BuildContext context) {
    // stretch + width infinity garantem constraint horizontal finita
    // para o FittedBox reduzir a fonte de verdade.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: _textAlign,
          style: TextStyle(fontSize: 11, color: AppColors.heading),
        ),
        const SizedBox(height: 2),
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignment,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              textAlign: _textAlign,
              style: TextStyles.inputTitle.copyWith(fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }
}
