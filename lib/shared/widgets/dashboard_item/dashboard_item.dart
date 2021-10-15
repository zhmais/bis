import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class DashboardItem extends StatelessWidget {
  final String imageAssetPath;
  final String label;
  final VoidCallback onTap;
  const DashboardItem({
    Key? key,
    required this.imageAssetPath,
    required this.label,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Image.asset(
              imageAssetPath,
              height: 52,
            ),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyles.dashboardItem,
            ),
          ],
        ),
      ),
    );
  }
}
