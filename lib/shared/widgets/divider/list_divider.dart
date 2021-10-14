import 'package:bis/shared/themes/app_colors.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';

class ListSeparator extends StatelessWidget {
  const ListSeparator({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DottedLine(
      dashColor: AppColors.caribbeanGreen,
      dashLength: 2,
    );
  }
}
