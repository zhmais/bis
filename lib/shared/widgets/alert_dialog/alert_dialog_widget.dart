import 'dart:io';

import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AlertDialogWidget extends StatelessWidget {
  final String title;
  final String message;
  final String positiveActionLabel;
  final VoidCallback positiveAction;
  final String? negativeActionLabel;
  final VoidCallback? negativeAction;
  const AlertDialogWidget(
      {Key? key,
      required this.title,
      required this.message,
      required this.positiveActionLabel,
      required this.positiveAction,
      this.negativeActionLabel,
      this.negativeAction})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Platform.isIOS
        ? buildIOSDialog(context)
        : buildMaterialDialog(context);
  }

  AlertDialog buildMaterialDialog(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: buildActions(context),
    );
  }

  CupertinoAlertDialog buildIOSDialog(BuildContext context) {
    return CupertinoAlertDialog(
      title: Text(title),
      content: Text(message),
      actions: buildActions(context),
    );
  }

  List<Widget> buildActions(BuildContext context) {
    List<Widget> actions = [];
    if (negativeActionLabel != null && negativeAction != null) {
      actions.add(TextButton(
          onPressed: negativeAction,
          child: Text(negativeActionLabel!,
              style: TextStyle(color: AppColors.heading))));
    }
    actions.add(ElevatedButton(
        onPressed: positiveAction, child: Text(positiveActionLabel)));

    return actions;
  }

  static Future<void> show(
      {required BuildContext context,
      required String title,
      required String message,
      required String positiveActionLabel,
      required VoidCallback positiveAction,
      final String? negativeActionLabel,
      final VoidCallback? negativeAction}) async {
    await showDialog(
        context: context,
        builder: (_) => AlertDialogWidget(
              title: title,
              message: message,
              positiveActionLabel: positiveActionLabel,
              positiveAction: positiveAction,
              negativeActionLabel: negativeActionLabel,
              negativeAction: negativeAction,
            ),
        barrierDismissible: false,
        barrierColor: Platform.isIOS ? Color(0x13000000) : Colors.black54);
  }
}
