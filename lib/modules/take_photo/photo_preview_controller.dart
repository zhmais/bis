import 'package:universal_io/io.dart';
import 'package:bis/shared/utils/platform_info.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'package:exif/exif.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;

class PhotoPreviewController {
  String? _photoPath;
  String get photoPath => _photoPath!;

  PhotoPreviewController(String photoPath) {
    _photoPath = photoPath;
  }

  Future<void> fixExifRotation() async {
    if (kIsWeb) return;
    await Future.delayed(Duration(milliseconds: 500));
    final originalFile = File(photoPath);
    Uint8List imageBytes = await originalFile.readAsBytes();

    final originalImage = img.decodeImage(imageBytes)!;
    final exifData = await readExifFromBytes(imageBytes);

    img.Image? fixedImage;

    // rotate
    if (exifData['Image Orientation']?.printable.contains('Vertical') ?? false) {
      fixedImage = img.copyRotate(originalImage, angle: -90);
    } else if (exifData['Image Orientation']?.printable.contains('90') ?? false) {
      fixedImage = img.copyRotate(originalImage, angle: -90);
    } else {
      fixedImage = img.copyRotate(originalImage, angle: 0);
    }

    if (isAndroid && fixedImage.height > fixedImage.width) {
      fixedImage = img.copyRotate(originalImage, angle: -90);
    }

    final fixedFile = await originalFile.writeAsBytes(img.encodeJpg(fixedImage), flush: true);
    final compressedBytes = await compressImage(fixedFile);
    await fixedFile.writeAsBytes(compressedBytes!);
  }

  static Future<Uint8List?> compressImage(File file, {int quality = 60}) async {
    return await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      quality: quality,
    );
  }
}
