import 'dart:io';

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
    final double statusbarHeight = MediaQuery.of(context).padding.top;
    final double elevation = Theme.of(context).appBarTheme.elevation ?? 4.0;

    return Material(
      elevation: elevation,
      borderRadius: borderRadius(),
      child: Column(
        children: [
          Container(height: statusbarHeight, color: AppColors.caribbeanGreen),
          Container(
            decoration: contentDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                              icon: Icon(
                                Icons.info_rounded,
                                color: Colors.white,
                              ),
                            ),
                            IconButton(
                              onPressed: () => controller.logout(this.context),
                              icon: Icon(
                                Icons.logout_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ]),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Divider(
                    color: Colors.white,
                    height: 0.5,
                    thickness: 0.5,
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                  child: FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 12.5,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: AppColors.caribbeanGreen,
                                child: Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.only(left: 4, right: 16),
                              child: Text(
                                'Olá ${Settings.instance.representativeName ?? ''}',
                                style: TextStyles.dashboardName,
                              ),
                            ),
                          ],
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
                        ]))
                      ],
                    ),
                  ),
                ),
                FittedBox(
                  child: IntrinsicHeight(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: 14, right: 14, bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Column(
                            children: [
                              Text(
                                'VENDAS DE HOJE',
                                style: TextStyles.dashboardValueLabel,
                              ),
                              SizedBox(height: 4),
                              FutureBuilder(
                                future: todaySalesValue,
                                builder: (_, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.done) {
                                    return Text(
                                      Utils.currencyFormatTwoDigit(
                                          snapshot.data as double),
                                      style: TextStyles.dashboardValue,
                                    );
                                  } else {
                                    return progressIndicator;
                                  }
                                },
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            child: VerticalDivider(
                                color: Colors.white, thickness: 1),
                          ),
                          Column(
                            children: [
                              Text(
                                'PEDIDOS HOJE',
                                style: TextStyles.dashboardValueLabel,
                              ),
                              SizedBox(height: 4),
                              FutureBuilder(
                                future: todaySales,
                                builder: (_, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.done) {
                                    return Text(
                                      (snapshot.data as int).toString(),
                                      style: TextStyles.dashboardValue,
                                    );
                                  } else {
                                    return progressIndicator;
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration contentDecoration() => BoxDecoration(
        color: AppColors.caribbeanGreen,
        borderRadius: borderRadius(),
      );

  BorderRadius borderRadius() => BorderRadius.only(
        bottomLeft: Radius.circular(16),
        bottomRight: Radius.circular(16),
      );

  Future<double> get todaySalesValue async =>
      await OrderRepository.instance.todaySalesValue();

  Future<int> get todaySales async =>
      await OrderRepository.instance.todaySales();

  String get currentDay => DateFormat('dd').format(DateTime.now());
  String get currentMonth => DateFormat('MMM', 'pt-br').format(DateTime.now());

  Widget get progressIndicator => Platform.isIOS
      ? CupertinoActivityIndicator()
      : Transform.scale(
          scale: 0.5,
          child: CircularProgressIndicator(),
        );
}
