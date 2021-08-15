import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';

class FutureProgressDialogWidget extends StatelessWidget {
  final Future<dynamic> future;
  final String? message;

  const FutureProgressDialogWidget({
    Key? key,
    required this.future,
    this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return FutureProgressDialog(
        future,
        progress: CupertinoActivityIndicator(radius: 22),
        decoration: BoxDecoration(backgroundBlendMode: null),
      );
    } else {
      return FutureProgressDialog(
        future,
        message: Text(message == null ? 'Aguarde...' : message!),
      );
    }
  }

  static Future<dynamic> show(BuildContext context, Future<dynamic> future,
      {bool rotate = false, String? message}) async {
    var result = await showDialog(
      context: context,
      builder: (_) => RotatedBox(
          quarterTurns: rotate ? 1 : 0,
          child: FutureProgressDialogWidget(future: future, message: message)),
      barrierDismissible: false,
      barrierColor: Platform.isIOS ? Color(0x13000000) : Colors.black54,
    );
    return result;
  }
}
