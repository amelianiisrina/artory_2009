import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Display and Headings
  static const TextStyle display = TextStyle(
    fontFamily: 'CormorantGaramond',
    fontSize: 36,
    fontWeight: FontWeight.w500,
    color: AppColors.deepPlum,
  );

  static const TextStyle pageHeading = TextStyle(
    fontFamily: 'CormorantGaramond',
    fontSize: 30,
    fontWeight: FontWeight.w500,
    color: AppColors.deepPlum,
  );

  static const TextStyle artworkTitle = TextStyle(
    fontFamily: 'CormorantGaramond',
    fontSize: 26,
    fontWeight: FontWeight.w500,
    color: AppColors.deepPlum,
  );

  // Section and Card
  static const TextStyle sectionHeading = TextStyle(
    fontFamily: 'InstrumentSans',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.deepPlum,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: 'InstrumentSans',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.deepPlum,
  );

  // Body and Supporting Text
  static const TextStyle body = TextStyle(
    fontFamily: 'InstrumentSans',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.primaryText,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: 'InstrumentSans',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.secondaryText,
  );

  static const TextStyle metadata = TextStyle(
    fontFamily: 'InstrumentSans',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.secondaryText,
  );

  // Interactive Elements
  static const TextStyle button = TextStyle(
    fontFamily: 'InstrumentSans',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static const TextStyle navigation = TextStyle(
    fontFamily: 'InstrumentSans',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.secondaryText,
  );
}