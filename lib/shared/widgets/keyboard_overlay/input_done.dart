import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class InputDone extends StatelessWidget {
  final String? actionLabel;
  const InputDone({Key? key, this.actionLabel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.actionInputBackground,
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: CupertinoButton(
            padding: EdgeInsets.only(right: 24, top: 8, bottom: 8),
            child: Text(
              actionLabel ?? 'Concluído',
              style: TextStyle(
                color: AppColors.iosBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              FocusScope.of(context).requestFocus(FocusNode());
            },
          ),
        ),
      ),
    );
  }
}
