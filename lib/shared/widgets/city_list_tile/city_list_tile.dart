import 'package:bis/shared/models/city.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class CityListTile extends StatelessWidget {
  final City city;
  final VoidCallback? onTap;

  const CityListTile({
    Key? key,
    required this.city,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${city.id} - ${city.name}',
              style: TextStyles.listTitle,
            ),
          ],
        ),
      ),
    );
  }
}
