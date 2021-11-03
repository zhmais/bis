import 'package:bis/modules/info/info_controller.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/widgets/app_bar/app_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarWidget(title: 'Info'),
      body: FutureBuilder(
        future: infoController.loadInfo(),
        builder: (_, snapshot) {
          if (snapshot.hasData) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/app_icon_light.png'),
                  Text(
                    'BIS',
                    style: GoogleFonts.montserrat(
                      color: AppColors.caribbeanGreen,
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 8,
                    ),
                  ),
                  Text(
                    'versão: ${infoController.version}',
                    style: GoogleFonts.montserrat(
                      color: AppColors.caribbeanGreen,
                      fontSize: 22,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    'compilação: ${infoController.buildNumber}',
                    style: GoogleFonts.montserrat(
                      color: AppColors.caribbeanGreen,
                      fontSize: 22,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 2,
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
