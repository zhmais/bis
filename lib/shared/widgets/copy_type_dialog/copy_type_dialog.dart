import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class CopyTypeDialog extends StatelessWidget {
  const CopyTypeDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Copiar pedido...',
        style: TextStyles.inputTitleLarge,
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 250,
            child: TextButton(
              onPressed: () => Navigator.of(context)..pop('CAB'),
              child: Text(
                '📕 Cabeçalho e Itens',
                style: TextStyles.dialogTitleBackgroundDense,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.caribbeanGreen,
              ),
            ),
          ),
          Container(
            width: 250,
            child: TextButton(
              onPressed: () => Navigator.pop(context, 'INT'),
              child: Text(
                '🗒️ Somente Itens',
                style: TextStyles.dialogTitleBackgroundDense,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.caribbeanGreen,
              ),
            ),
          )
        ],
      ),
    );
  }

  static Future<void> show(BuildContext context) async {
    return await showDialog(context: context, barrierDismissible: false, builder: (_) => CopyTypeDialog());
  }
}
