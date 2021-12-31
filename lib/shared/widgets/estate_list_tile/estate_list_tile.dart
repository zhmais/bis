import 'package:bis/shared/models/estate.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class EstateListTile extends StatelessWidget {
  final Estate estate;
  final VoidCallback? onTap;

  const EstateListTile({
    Key? key,
    required this.estate,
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
              '${estate.uf} - ${estate.name}',
              style: TextStyles.listTitle,
            ),
          ],
        ),
      ),
    );
  }
}
