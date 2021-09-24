import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DropdownSearch2<T> extends StatelessWidget {
  final List<T>? items;
  final T? selectedItem;
  final String labelText;
  final String popupTitle;
  final VoidCallback onTap;

  const DropdownSearch2({
    Key? key,
    required this.items,
    required this.selectedItem,
    required this.labelText,
    required this.popupTitle,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      onTap: () async => await openSearchDialog(context),
      decoration: InputDecoration(
        labelText: labelText,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        suffixIcon: Icon(Icons.arrow_drop_down_rounded),
      ),
    );
  }

  Future<T?> openSearchDialog(BuildContext context) async {
    final result = await showDialog(
      barrierDismissible: true,
      context: context,
      builder: (context) => Dialog(
        elevation: 0,
        child: contentBox(),
      ),
    );
    return result;
  }

  Widget contentBox() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'This is the dialog content',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        )
      ],
    );
  }
}
