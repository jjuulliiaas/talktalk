import 'package:flutter/cupertino.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_radii.dart';
import 'package:talktalk/core/theme/app_spacing.dart';
import 'package:talktalk/core/theme/app_typography.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.placeholder,
    required this.onChanged,
  });

  final String placeholder;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      placeholder: placeholder,
      onChanged: onChanged,
      style: AppTypography.body,
      placeholderStyle: AppTypography.body.copyWith(
        color: AppColors.textSecondary,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.s,
      ),
      prefix: const Padding(
        padding: EdgeInsets.only(left: AppSpacing.m),
        child: Icon(
          CupertinoIcons.search,
          size: 18,
          color: AppColors.textSecondary,
        ),
      ),
      clearButtonMode: OverlayVisibilityMode.editing,
      textInputAction: TextInputAction.search,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.input),
        border: Border.all(color: AppColors.borderLight),
      ),
    );
  }
}
