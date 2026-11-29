import 'package:flutter/cupertino.dart';

import 'package:talktalk/core/theme/app_colors.dart';

class AppTypography {
  AppTypography._();

  static const _family = 'Nunito';

  static const largeTitle = TextStyle(
    fontFamily: _family,
    fontSize: 34,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
  );

  static const word = TextStyle(
    fontFamily: _family,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  // body
  static const body = TextStyle(
    fontFamily: _family,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const contextItalic = TextStyle(
    fontFamily: _family,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    fontStyle: FontStyle.italic,
    color: AppColors.textPrimary,
  );

  static const sectionLabel = TextStyle(
    fontFamily: _family,
    fontSize: 13,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.6,
    color: AppColors.textSecondary,
  );

  static const button = TextStyle(
    fontFamily: _family,
    fontSize: 17,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static const tabLabel = TextStyle(
    fontFamily: _family,
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );
}
