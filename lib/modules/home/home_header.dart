import 'package:bis/shared/utils/platform_info.dart';

import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/modules/home/home_controller.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HomeHeader extends StatelessWidget {
  final BuildContext context;
  const HomeHeader({Key? key, required this.context}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = HomeController();
    final double statusbarHeight = MediaQuery.paddingOf(context).top;

    // Sem elevation + BorderRadius.only: no iOS o Metal/Impeller corrompe
    // essa combinação (triângulo da cor do stroke/sombra).
    return ColoredBox(
      color: AppColors.caribbeanGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: statusbarHeight),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                Row(
                  children: [
                    IconButton(
                      onPressed: () => controller.info(this.context),
                      icon: const Icon(
                        Icons.info_rounded,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      onPressed: () => controller.logout(this.context),
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Divider(
              color: Colors.white,
              height: 1,
              thickness: 0.5,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 12.5,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.caribbeanGreen,
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, right: 16),
                    child: Text(
                      'Olá ${Settings.instance.representativeName ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.dashboardName,
                    ),
                  ),
                ),
                Text.rich(TextSpan(children: [
                  TextSpan(
                    text: '$currentDay',
                    style: TextStyles.dashboardMonth,
                  ),
                  TextSpan(
                    text: '/$currentMonth',
                    style: TextStyles.dashboardDay,
                  ),
                ])),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 14, bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'VENDAS DE HOJE',
                        style: TextStyles.dashboardValueLabel,
                      ),
                      const SizedBox(height: 4),
                      FutureBuilder(
                        future: todaySalesValue,
                        builder: (_, snapshot) {
                          if (snapshot.connectionState == ConnectionState.done) {
                            return Text(
                              Utils.currencyFormatTwoDigit(snapshot.data as double),
                              style: TextStyles.dashboardValue,
                            );
                          }
                          return progressIndicator;
                        },
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: Colors.white,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'PEDIDOS HOJE',
                        style: TextStyles.dashboardValueLabel,
                      ),
                      const SizedBox(height: 4),
                      FutureBuilder(
                        future: todaySales,
                        builder: (_, snapshot) {
                          if (snapshot.connectionState == ConnectionState.done) {
                            return Text(
                              (snapshot.data as int).toString(),
                              style: TextStyles.dashboardValue,
                            );
                          }
                          return progressIndicator;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<double> get todaySalesValue async =>
      await OrderRepository.instance.todaySalesValue();

  Future<int> get todaySales async => await OrderRepository.instance.todaySales();

  String get currentDay => DateFormat('dd').format(DateTime.now());
  String get currentMonth => DateFormat('MMM', 'pt-br').format(DateTime.now());

  Widget get progressIndicator => isIOS
      ? const CupertinoActivityIndicator()
      : Transform.scale(
          scale: 0.5,
          child: const CircularProgressIndicator(),
        );
}
