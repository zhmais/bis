import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/material.dart';

class DismissiblePhoto extends StatelessWidget {
  const DismissiblePhoto({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blue,
      child: Align(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Icon(
              Icons.photo_camera,
              color: Colors.white,
            ),
            Text(
              " Foto",
              style: TextStyles.dismissible,
              textAlign: TextAlign.right,
            ),
            SizedBox(
              width: 20,
            ),
          ],
        ),
        alignment: Alignment.centerRight,
      ),
    );
  }
}
