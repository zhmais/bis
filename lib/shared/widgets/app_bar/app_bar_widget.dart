import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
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

  /// Conteúdo abaixo do status bar: logo (48) + divisor (1) + título (40) + padding inferior (8).
  static const double _contentHeight = 97;

  static double get _statusBarHeight {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return 47;
    return MediaQueryData.fromView(views.first).padding.top;
  }

  @override
  Size get preferredSize => Size.fromHeight(
        DesktopMetrics.active ? 64 : _contentHeight + _statusBarHeight,
      );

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
    final desktop = isDesktopWeb(context);
    if (desktop) {
      return ColoredBox(
        color: AppColors.caribbeanGreen,
        child: SizedBox(
          height: 64,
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

    // Sem elevation / borderRadius parcial: evita artefato triangular no iOS
    // (Impeller/Metal). Altura acompanha o status bar real do aparelho.
    final topInset = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: AppColors.caribbeanGreen,
      child: SizedBox(
        height: preferredSize.height,
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.only(top: topInset),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/app_icon_splash.png',
                            height: 40,
                          ),
                          const SizedBox(width: 4),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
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
                        ],
                      ),
                      Row(children: actions ?? const []),
                    ],
                  ),
                ),
                const Divider(
                  color: Colors.white,
                  height: 1,
                  thickness: 0.5,
                ),
                SizedBox(
                  height: 40,
                  child: Row(
                    children: [
                      Visibility(
                        visible: showBackButton ?? true,
                        replacement: const SizedBox(width: 10),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                          onPressed: () => _handleBack(context),
                          icon: Icon(
                            isIOS
                                ? Icons.arrow_back_ios_new
                                : Icons.arrow_back,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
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
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
