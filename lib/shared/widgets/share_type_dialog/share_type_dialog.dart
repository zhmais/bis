import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ShareTypeDialog extends StatelessWidget {
  const ShareTypeDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Compartilhar como...',
        style: GoogleFonts.montserrat(fontWeight: FontWeight.w300),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 150,
            child: TextButton(
              onPressed: () => Navigator.of(context)..pop('TXT'),
              child: Text(
                'Texto',
                style: TextStyles.dialogTitleBackgroundDense,
              ),
              style: ElevatedButton.styleFrom(
                primary: AppColors.caribbeanGreen,
              ),
            ),
          ),
          Container(
            width: 150,
            child: TextButton(
              onPressed: () => Navigator.pop(context, 'PDF'),
              child: Text(
                'PDF',
                style: TextStyles.dialogTitleBackgroundDense,
              ),
              style: ElevatedButton.styleFrom(
                primary: AppColors.caribbeanGreen,
              ),
            ),
          )
        ],
      ),
    );
  }

  static Future<void> show(BuildContext context) async {
    return await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => ShareTypeDialog());
  }
}
