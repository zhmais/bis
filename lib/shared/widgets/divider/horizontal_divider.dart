import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/material.dart';

class HorizontalDivider extends StatelessWidget {
  final Color? color;
  final double? height;
  final double? thickness;

  const HorizontalDivider({
    Key? key,
    this.color,
    this.height,
    this.thickness,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: color ?? AppColors.stroke,
      height: height ?? 1,
      thickness: thickness ?? 1,
    );
  }
}
