import 'package:bis/shared/models/group.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class GroupListTile extends StatelessWidget {
  final Group group;
  final VoidCallback? onTap;

  const GroupListTile({
    Key? key,
    required this.group,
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
              '${group.id} - ${group.name}',
              style: TextStyles.listTitle,
            ),
          ],
        ),
      ),
    );
  }
}
