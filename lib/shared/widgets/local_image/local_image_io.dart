import 'dart:io';

import 'package:flutter/material.dart';

Widget buildLocalImage(String path, {double? height, BoxFit? fit}) {
  return Image.file(
    File(path),
    height: height,
    fit: fit,
    errorBuilder: (_, __, ___) => const Text('Não foi possível exibir a imagem'),
  );
}
