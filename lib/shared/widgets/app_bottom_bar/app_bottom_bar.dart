import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/material.dart';

/// Rodapé com fundo sólido e um único inset do home indicator (iOS).
///
/// Use no lugar de `SafeArea` + `Column` em `bottomNavigationBar`.
class AppBottomBar extends StatelessWidget {
  final List<Widget> children;
  final Color? color;

  const AppBottomBar({
    Key? key,
    required this.children,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Material(
      color: color ?? AppColors.background,
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }
}
