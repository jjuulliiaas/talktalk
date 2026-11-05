import 'package:flutter/cupertino.dart';
import 'package:talktalk/core/theme/app_typography.dart';

import '../../../../core/theme/app_spacing.dart';

class VocabularyHeader extends StatelessWidget {
  const VocabularyHeader({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('My Vocabulary', style: AppTypography.largeTitle),
          CupertinoButton.filled(onPressed: onAdd, child: Text('+')),
        ],
      ),
    );
  }
}
