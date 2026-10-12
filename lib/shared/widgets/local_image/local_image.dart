import 'package:bis/shared/widgets/local_image/local_image_io.dart'
    if (dart.library.html) 'package:bis/shared/widgets/local_image/local_image_web.dart' as impl;
import 'package:flutter/material.dart';

class LocalImage extends StatelessWidget {
  final String path;
  final double? height;
  final BoxFit? fit;

  const LocalImage({
    Key? key,
    required this.path,
    this.height,
    this.fit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return impl.buildLocalImage(path, height: height, fit: fit);
  }
}
