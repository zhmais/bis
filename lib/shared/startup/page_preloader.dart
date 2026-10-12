import 'package:bis/shared/themes/app_images.dart';
import 'package:flutter/widgets.dart';

/// Decodes images used by the next screens while the current one is still visible.
class PagePreloader {
  static bool _started = false;

  static void warm(BuildContext context) {
    if (_started || !context.mounted) return;
    _started = true;

    final assets = <String>[
      AppImages.appIconLight,
      AppImages.appIconSplash,
      AppImages.people,
      AppImages.list,
      AppImages.shoppingBag,
      AppImages.attachMoney,
      AppImages.trendingUp,
      AppImages.analytics,
    ];

    for (final asset in assets) {
      precacheImage(AssetImage(asset), context);
    }
  }
}
