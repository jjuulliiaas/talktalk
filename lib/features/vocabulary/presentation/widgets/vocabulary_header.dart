import 'package:flutter/cupertino.dart';
import 'package:talktalk/core/theme/app_spacing.dart';
import 'package:talktalk/core/theme/app_typography.dart';

class VocabularyHeader extends StatelessWidget {
  const VocabularyHeader({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('My Vocabulary', style: AppTypography.largeTitle),
          CupertinoButton.filled(onPressed: onAdd, child: const Text('+')),
        ],
      ),
    );
  }
}
