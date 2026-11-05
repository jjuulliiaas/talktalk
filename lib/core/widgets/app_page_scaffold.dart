import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_gradients.dart';

class AppPageScaffold extends StatelessWidget {
  const AppPageScaffold({super.key, this.navigationBar, required this.child});

  final ObstructingPreferredSizeWidget? navigationBar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
            child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  gradient: AppGradients.pageGlow
                ),
            )
        ),
        CupertinoPageScaffold(
          backgroundColor: Colors.transparent,
            navigationBar: navigationBar,
            child: child
        )
      ],
    );
  }
}
