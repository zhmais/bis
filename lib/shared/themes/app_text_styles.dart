import 'package:bis/shared/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TextStyles {
  static final titleLogin = GoogleFonts.lexendDeca(
    fontSize: 52,
    fontWeight: FontWeight.w600,
    color: AppColors.heading,
    letterSpacing: 6,
  );
  static final inputTitle = GoogleFonts.lexendDeca(
    fontSize: 22,
    fontWeight: FontWeight.w300,
    color: AppColors.heading,
  );
  static final inputTitleLarge = GoogleFonts.lexendDeca(
    fontSize: 26,
    fontWeight: FontWeight.w300,
    color: AppColors.heading,
  );
  static final buttonBackground = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.background,
  );
  static final buttonBackgroundLarge = GoogleFonts.inter(
    fontSize: 26,
    fontWeight: FontWeight.w400,
    color: AppColors.background,
  );
}
