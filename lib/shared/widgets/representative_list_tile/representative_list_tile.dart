import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

import '../../models/representatives.dart';

class RepresentativeListTile extends StatelessWidget {
  final Representatives representative;
  final VoidCallback? onTap;

  const RepresentativeListTile({
    Key? key,
    required this.representative,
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
              '${representative.idRep} - ${representative.name}',
              style: TextStyles.listTitle,
            ),
          ],
        ),
      ),
    );
  }
}
