import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final double _preferredSize = 115;
  final String title;
  final VoidCallback? onBack;
  final bool? showBackButton;
  final List<Widget>? actions;
  final bool? onWillPop;

  const AppBarWidget({
    Key? key,
    required this.title,
    this.onBack,
    this.showBackButton,
    this.actions,
    this.onWillPop,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(DesktopMetrics.active ? 64 : _preferredSize);

  void _handleBack(BuildContext context) {
    if (onWillPop == true) {
      Navigator.maybePop(context);
    } else if (onBack != null) {
      onBack!();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Recalcula no build para acompanhar redimensionamento do viewport.
    final desktop = isDesktopWeb(context);
    if (desktop) {
      return Material(
        elevation: 2,
        color: AppColors.caribbeanGreen,
        child: SizedBox(
          height: preferredSize.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Visibility(
                  visible: showBackButton ?? true,
                  replacement: const SizedBox(width: 12),
                  child: IconButton(
                    onPressed: () => _handleBack(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                ...?actions,
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      elevation: 4,
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(16),
        bottomRight: Radius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.caribbeanGreen,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/app_icon_splash.png',
                        height: 48,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'BIS',
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 8.5,
                              ),
                            ),
                            Text(
                              'SISTEMAS',
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(children: actions ?? []),
                ],
              ),
              Divider(
                color: Colors.white,
                height: 0.5,
                thickness: 0.5,
              ),
              Row(
                children: [
                  Visibility(
                    visible: showBackButton ?? true,
                    replacement: SizedBox(height: 48, width: 10),
                    child: IconButton(
                        onPressed: () => _handleBack(context),
                        icon: Icon(
                          isIOS
                              ? Icons.arrow_back_ios_new
                              : Icons.arrow_back,
                          color: Colors.white,
                        )),
                  ),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
