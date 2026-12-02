
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Display and Headings
  static final TextStyle display = GoogleFonts.cormorantGaramond(
    fontSize: 36,
    fontWeight: FontWeight.w500,
    color: AppColors.deepPlum,
  );

  static final TextStyle pageHeading = GoogleFonts.cormorantGaramond(
    fontSize: 30,
    fontWeight: FontWeight.w500,
    color: AppColors.deepPlum,
  );

  static final TextStyle artworkTitle = GoogleFonts.cormorantGaramond(
    fontSize: 26,
    fontWeight: FontWeight.w500,
    color: AppColors.deepPlum,
  );

  // Section and Card
  static final TextStyle sectionHeading = GoogleFonts.instrumentSans(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.deepPlum,
  );

  static final TextStyle cardTitle = GoogleFonts.instrumentSans(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.deepPlum,
  );

  // Body and Supporting Text
  static final TextStyle body = GoogleFonts.instrumentSans(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.primaryText,
  );

  static final TextStyle caption = GoogleFonts.instrumentSans(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.secondaryText,
  );

  static final TextStyle metadata = GoogleFonts.instrumentSans(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.secondaryText,
  );

  // Interactive Elements
  static final TextStyle button = GoogleFonts.instrumentSans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static final TextStyle navigation = GoogleFonts.instrumentSans(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.secondaryText,
  );
}