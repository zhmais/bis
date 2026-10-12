import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class ShareTypeDialog extends StatelessWidget {
  const ShareTypeDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Compartilhar como...',
        style: TextStyles.inputTitleLarge,
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 150,
            child: TextButton(
              onPressed: () => Navigator.pop(context, 'TXT'),
              child: Text(
                '💬 Texto',
                style: TextStyles.dialogTitleBackgroundDense,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.caribbeanGreen,
              ),
            ),
          ),
          Container(
            width: 150,
            child: TextButton(
              onPressed: () => Navigator.pop(context, 'PDF'),
              child: Text(
                '📧 PDF',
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

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (_) => const ShareTypeDialog(),
    );
  }
}
