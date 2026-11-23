import 'package:flutter/cupertino.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_typography.dart';

class AppTheme {
  AppTheme._();

  static CupertinoThemeData get theme => const CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.tiffanyBlue,
    scaffoldBackgroundColor: AppColors.background,
    barBackgroundColor: AppColors.surface,
    textTheme: CupertinoTextThemeData(
      textStyle: AppTypography.body,
      navLargeTitleTextStyle: AppTypography.largeTitle,
      tabLabelTextStyle: AppTypography.tabLabel,
    ),
  );
}
