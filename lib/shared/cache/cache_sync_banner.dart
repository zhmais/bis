import 'package:bis/shared/cache/cache_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/material.dart';

/// Non-blocking hint while expired catalogs refresh in the background.
class CacheSyncBanner extends StatelessWidget {
  const CacheSyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<CacheSyncState>(
      valueListenable: CacheController.instance.syncState,
      builder: (context, state, _) {
        if (!state.running) return const SizedBox.shrink();
        return LinearProgressIndicator(
          minHeight: 3,
          value: state.progress,
          color: AppColors.caribbeanGreen,
          backgroundColor: AppColors.stroke,
        );
      },
    );
  }
}
