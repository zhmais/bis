import 'package:universal_io/io.dart';
import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/modules/take_photo/photo_preview_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/app_bottom_bar/app_bottom_bar.dart';
import 'package:bis/shared/widgets/local_image/local_image.dart';
import 'package:bis/shared/widgets/set_buttons/set_label_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhotoPreviewPage extends StatelessWidget {
  final String photoPath;

  const PhotoPreviewPage({Key? key, required this.photoPath}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = PhotoPreviewController(photoPath);

    if (kIsWeb) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.paoloVeroneseGreen,
          foregroundColor: Colors.white,
          title: const Text('Conferir foto'),
        ),
        body: FutureBuilder(
          future: controller.fixExifRotation(),
          builder: (_, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: LocalImage(path: controller.photoPath, fit: BoxFit.contain)),
                  ),
                ),
                AppBottomBar(
                  children: [
                    SetLabelButtons(
                      labelPrimary: 'Tirar outra foto',
                      onTapPrimary: () => Navigator.pop(context, false),
                      enableSecondaryColor: true,
                      labelSecondary: 'Usar esta foto',
                      onTapSecondary: () => Navigator.pop(context, true),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );
    }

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
