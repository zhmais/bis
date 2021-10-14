import 'dart:io';

import 'package:bis/database/repositories/order_repository.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/themes/app_colors.dart';
import 'package:bis/shared/themes/app_text_styles.dart';
import 'package:bis/shared/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HomeAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final double _preferredSize = 196.5;
  final VoidCallback logOut;

  const HomeAppBarWidget({
    Key? key,
    required this.logOut,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(_preferredSize);

  @override
  Widget build(BuildContext context) {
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
                  PopupMenuButton(
                      icon: Icon(Icons.more_vert, color: Colors.white),
                      itemBuilder: (context) => [
                            PopupMenuItem(
                              child: Text('Sair'),
                              onTap: logOut,
                            )
                          ]),
                ],
              ),
              Divider(
                color: Colors.white,
                height: 0.5,
                thickness: 0.5,
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 16.5,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.caribbeanGreen,
                            child: Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Olá ${Settings.instance.representativeName ?? ''}',
                          style: TextStyles.dashboardName,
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
              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text(
                          'VENDAS DE HOJE',
                          style: TextStyles.dashboardValueLabel,
                        ),
                        SizedBox(height: 8),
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
                    VerticalDivider(color: Colors.white, thickness: 1),
                    Column(
                      children: [
                        Text(
                          'PEDIDOS HOJE',
                          style: TextStyles.dashboardValueLabel,
                        ),
                        SizedBox(height: 8),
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
            ],
          ),
        ),
      ),
    );
  }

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
