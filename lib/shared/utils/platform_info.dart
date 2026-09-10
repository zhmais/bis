import 'package:flutter/foundation.dart';

bool get isIOS =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

bool get isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
