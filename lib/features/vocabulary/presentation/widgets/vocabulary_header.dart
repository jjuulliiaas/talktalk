import 'package:flutter/cupertino.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_spacing.dart';
import 'package:talktalk/core/theme/app_typography.dart';
import 'package:talktalk/core/widgets/puffy_button.dart';

class VocabularyHeader extends StatelessWidget {
  const VocabularyHeader({super.key, required this.onAdd});

  /// `null` hides the button (the empty state shows its own).
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('My Vocabulary', style: AppTypography.largeTitle),
          PuffyButton(
            circleSize: 50,
            onPressed: onAdd,
            child: const Icon(
              CupertinoIcons.add,
              color: AppColors.tiffanyText,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}
