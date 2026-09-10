import 'package:universal_io/io.dart';
import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/take_photo/photo_preview_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhotoPreviewPage extends StatelessWidget {
  final String photoPath;

  const PhotoPreviewPage({Key? key, required this.photoPath}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = PhotoPreviewController(photoPath);

    return SafeArea(
      child: RotatedBox(
        quarterTurns: 1,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark,
            child: FutureBuilder(
              future: controller.fixExifRotation(),
              builder: (_, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return Row(
                    children: [
                      Expanded(
                        flex: 9,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Image.file(File(controller.photoPath)),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: RotatedBox(
                          quarterTurns: 3,
                          child: SetLabelButtons(
                            labelPrimary: '📷 Tirar outra foto',
                            onTapPrimary: () => Navigator.pop(context, false),
                            enableSecondaryColor: true,
                            labelSecondary: '✅ Essa está boa',
                            onTapSecondary: () => Navigator.pop(context, true),
                          ),
                        ),
                      )
                    ],
                  );
                } else {
                  return Container(
                    child: Center(
                      child: isIOS ? CupertinoActivityIndicator(radius: 22) : CircularProgressIndicator(),
                    ),
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
