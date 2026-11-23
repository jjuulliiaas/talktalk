import 'package:flutter/cupertino.dart';
import 'package:talktalk/core/theme/app_colors.dart';

class AppGradients {
  AppGradients._();

  static const pageGlow = RadialGradient(
    center: Alignment.topRight,
    radius: 1.1,
    colors: [AppColors.amberSoft, AppColors.background],
  );
}
