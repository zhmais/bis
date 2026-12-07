import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/divider/divider_widget.dart';
import 'package:bis/shared/widgets/label_button/label_button.dart';
import 'package:flutter/material.dart';

class SetLabelButtons extends StatelessWidget {
  final String labelPrimary;
  final VoidCallback onTapPrimary;
  final String labelSecondary;
  final VoidCallback onTapSecondary;
  final bool enablePrimaryColor;
  final bool enableSecondaryColor;
  final bool showSecondary;
  const SetLabelButtons({
    Key? key,
    required this.labelPrimary,
    required this.onTapPrimary,
    required this.labelSecondary,
    required this.onTapSecondary,
    this.enablePrimaryColor = false,
    this.enableSecondaryColor = false,
    this.showSecondary = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Inset inferior fica no AppBottomBar — evita SafeArea aninhado.
    return ColoredBox(
      color: AppColors.background,
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            if (enablePrimaryColor) ...[
              LabelButton.primary(
                label: labelPrimary,
                onPressed: onTapPrimary,
              ),
            ] else ...[
              LabelButton.heading(
                label: labelPrimary,
                onPressed: onTapPrimary,
              ),
            ],
            if (showSecondary) ...[
              const DividerWidget(height: 56),
              if (enableSecondaryColor) ...[
                LabelButton.primary(
                  label: labelSecondary,
                  onPressed: onTapSecondary,
                ),
              ] else ...[
                LabelButton.heading(
                  label: labelSecondary,
                  onPressed: onTapSecondary,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
