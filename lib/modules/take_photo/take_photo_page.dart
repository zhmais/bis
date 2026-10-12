import 'package:bis/modules/take_photo/take_photo_controller.dart';
import 'package:bis/modules/take_photo/take_photo_status.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class TakePhotoPage extends StatefulWidget {
  // just for E2E test. if true we create our images names from datetime.
  // Else it's just a name to assert image exists
  final bool randomPhotoName;

  const TakePhotoPage({Key? key, this.randomPhotoName = true}) : super(key: key);

  @override
  TakePhotoPageState createState() => TakePhotoPageState();
}

class TakePhotoPageState extends State<TakePhotoPage> {
  final controller = TakePhotoController();

  @override
  void initState() {
    controller.getAvailableCameras();
    controller.statusNotifier.addListener(() {});

    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget _statusMessage(TakePhotoStatus status) {
    if (status.hasError) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(status.error, textAlign: TextAlign.center, style: TextStyles.buttonBackground),
      );
    }
    return const CircularProgressIndicator();
  }

  Widget _webCamera(TakePhotoStatus status) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Centralize o arquivo para tirar a foto'),
      ),
      body: status.showCamera
          ? Column(
              children: [
                Expanded(child: Center(child: controller.cameraController!.buildPreview())),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.caribbeanGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      ),
                      onPressed: () => controller.takePhoto(context),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Capturar'),
                    ),
                  ),
                ),
              ],
            )
          : Center(child: _statusMessage(status)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return ValueListenableBuilder<TakePhotoStatus>(
        valueListenable: controller.statusNotifier,
        builder: (_, status, __) => _webCamera(status),
      );
    }

    return SafeArea(
      top: true,
      bottom: true,
      left: true,
      right: true,
      child: Stack(
        children: [
          ValueListenableBuilder<TakePhotoStatus>(
              valueListenable: controller.statusNotifier,
              builder: (_, status, __) {
                if (status.showCamera) {
                  return Container(
                    color: AppColors.paoloVeroneseGreen,
                    child: controller.cameraController!.buildPreview(),
                  );
                } else {
                  return Container();
                }
              }),
          RotatedBox(
            quarterTurns: 1,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.black,
                centerTitle: true,
                title: Text(
                  "Centralize o arquivo para tirar a foto",
                  style: TextStyles.buttonBackground,
                ),
                leading: BackButton(
                  color: AppColors.background,
                ),
              ),
              body: Column(
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.black.withOpacity(0.6),
                      child: Center(
                          child: ValueListenableBuilder<TakePhotoStatus>(
                        valueListenable: controller.statusNotifier,
                        builder: (_, status, __) {
                          if (status.showCamera) {
                            return Text('Toque na tela para capturar a foto', style: TextStyles.buttonBackground);
                          }
                          if (status.hasError) {
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(status.error, textAlign: TextAlign.center, style: TextStyles.buttonBackground),
                            );
                          }
                          return const CircularProgressIndicator();
                        },
                      )),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: GestureDetector(
                      onTap: () => controller.takePhoto(context),
                      child: Container(
                        color: Colors.transparent,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.black.withOpacity(0.6),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
