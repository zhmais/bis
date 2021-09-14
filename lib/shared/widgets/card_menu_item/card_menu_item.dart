import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class CardMenuItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  const CardMenuItem({
    Key? key,
    required this.icon,
    required this.text,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Icon(
                    icon,
                    color: AppColors.background,
                    size: 26,
                  ),
                ),
                decoration: BoxDecoration(
                    color: AppColors.paoloVeroneseGreen,
                    borderRadius: BorderRadius.circular(26)),
              ),
              Expanded(
                child: Text(
                  text,
                  style: TextStyles.inputTitleLarge,
                  textAlign: TextAlign.center,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
