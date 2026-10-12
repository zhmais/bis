import 'package:bis/modules/info/info_controller.dart';
import 'package:bis/shared/layout/desktop_layout.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:bis/shared/widgets/app_scaffold/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InfoPage extends StatefulWidget {
  const InfoPage({Key? key}) : super(key: key);

  @override
  _InfoPageState createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage> {
  final infoController = InfoController();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: Colors.white,
      appBar: AppBarWidget(title: 'Info'),
      body: FutureBuilder(
        future: infoController.loadInfo(),
        builder: (_, snapshot) {
          if (snapshot.hasData) {
            final desktop = DesktopMetrics.active;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/app_icon_light.png', height: desktop ? 120 : null),
                  Text(
                    'BIS',
                    style: GoogleFonts.montserrat(
                      color: AppColors.caribbeanGreen,
                      fontSize: desktop ? 40 : 48,
                      fontWeight: FontWeight.w300,
                      letterSpacing: desktop ? 6 : 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'versão ${infoController.version}  ·  compilação ${infoController.buildNumber}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: AppColors.caribbeanGreen,
                      fontSize: desktop ? 16 : 22,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Center();
          }
        },
      ),
    );
  }
}
