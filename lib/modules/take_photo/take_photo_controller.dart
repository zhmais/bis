import 'package:bis/modules/take_photo/take_photo_status.dart';
import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class TakePhotoController {
  final statusNotifier = ValueNotifier<TakePhotoStatus>(TakePhotoStatus());
  TakePhotoStatus get status => statusNotifier.value;
  set status(TakePhotoStatus status) => statusNotifier.value = status;

  CameraController? cameraController;

  void getAvailableCameras() async {
    try {
      final response = await availableCameras();
      final camera = response.firstWhere((element) => element.lensDirection == CameraLensDirection.back);
      cameraController = CameraController(camera, ResolutionPreset.high, enableAudio: false);
      await cameraController!.initialize();
      await cameraController!.setFocusMode(FocusMode.auto);
      await cameraController!.lockCaptureOrientation();
      status = TakePhotoStatus.available();
    } catch (e) {
      status = TakePhotoStatus.error(e.toString());
    }
  }

  takePhoto(BuildContext context) async {
    try {
      final image = await cameraController!.takePicture();

      final accept = await Navigator.pushNamed(context, '/photo_preview', arguments: image.path);

      if (accept! as bool) {
        Navigator.pop(context, image.path);
      }
    } catch (e) {
      print(e);
    }
  }

  void dispose() {
    statusNotifier.dispose();
    if (status.showCamera) {
      cameraController!.dispose();
    }
  }
}
