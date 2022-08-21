import 'package:bis/shared/models/region.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class RegionListTile extends StatelessWidget {
  final Region region;
  final VoidCallback? onTap;

  const RegionListTile({
    Key? key,
    required this.region,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${region.regionId} - ${region.name}',
              style: TextStyles.listTitle,
            ),
          ],
        ),
      ),
    );
  }
}
