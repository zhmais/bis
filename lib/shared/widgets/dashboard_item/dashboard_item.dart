import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class DashboardItem extends StatelessWidget {
  final IconData? icon;
  final Image? image;
  final String label;
  final VoidCallback onTap;
  const DashboardItem({
    Key? key,
    this.icon,
    this.image,
    required this.label,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            icon == null
                ? Image.asset('images/menu_customers.png')
                : Icon(
                    icon,
                    color: AppColors.caribbeanGreen,
                    size: 32,
                  ),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyles.dashboardItem,
            ),
            // Icon(
            //   Icons.chevron_right_outlined,
            //   color: AppColors.caribbeanGreen,
            //   size: 32,
            // )
          ],
        ),
      ),
    );
  }
}
