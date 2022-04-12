import 'package:camera/camera.dart';

class TakePhotoStatus {
  final bool isAvailable;
  final String error;

  TakePhotoStatus({this.isAvailable = false, this.error = ""});

  factory TakePhotoStatus.available() => TakePhotoStatus(isAvailable: true);

  factory TakePhotoStatus.error(String message) =>
      TakePhotoStatus(error: message);

  bool get showCamera => isAvailable && error.isEmpty;

  bool get hasError => error.isNotEmpty;

  TakePhotoStatus copyWith({
    bool? isAvailable,
    String? error,
    CameraController? cameraController,
  }) {
    return TakePhotoStatus(
      isAvailable: isAvailable ?? this.isAvailable,
      error: error ?? this.error,
    );
  }
}
