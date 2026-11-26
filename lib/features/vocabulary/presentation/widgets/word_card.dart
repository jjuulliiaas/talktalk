import 'package:flutter/cupertino.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_radii.dart';
import 'package:talktalk/core/theme/app_spacing.dart';
import 'package:talktalk/core/theme/app_typography.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_category.dart';
import 'package:talktalk/features/vocabulary/domain/entities/word_entry.dart';

class WordCard extends StatelessWidget {
  const WordCard({super.key, required this.word, required this.onFavorite});

  final WordEntry word;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final tint = _CategoryTint.of(word.category);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, tint.soft],
        ),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: tint.edge, width: 1.5),
        boxShadow: [
          BoxShadow(color: tint.edge, offset: const Offset(0, 4)),
          BoxShadow(color: tint.soft, blurRadius: 24),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(word.term, style: AppTypography.word)),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size.square(44),
                onPressed: onFavorite,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.babyPinkSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    word.isFavorite
                        ? CupertinoIcons.heart_fill
                        : CupertinoIcons.heart,
                    size: 18,
                    color: AppColors.babyPinkShadow,
                  ),
                ),
              ),
            ],
          ),
          if (word.definition != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              word.definition!,
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (word.contextSentence != null) ...[
            const SizedBox(height: AppSpacing.s),
            _ExampleBox(word.contextSentence!),
          ],
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              _CategoryPill(word.category.label, tint),
              const Spacer(),
              _ProgressBars(word.repetitionLevel),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExampleBox extends StatelessWidget {
  const _ExampleBox(this.sentence);

  final String sentence;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.button),
        border: const Border(
          left: BorderSide(color: AppColors.butterYellowShadow, width: 3),
        ),
      ),
      child: Text(sentence, style: AppTypography.contextItalic),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill(this.label, this.tint);

  final String label;
  final _CategoryTint tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: tint.soft,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Text(
        label,
        style: AppTypography.tabLabel.copyWith(color: tint.text),
      ),
    );
  }
}

class _ProgressBars extends StatelessWidget {
  const _ProgressBars(this.level);

  final int level;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < kMaxRepetitionLevel; i++)
          Container(
            width: 18,
            height: 6,
            margin: const EdgeInsets.only(left: AppSpacing.xxs),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              color: i < level ? AppColors.matchaMint : AppColors.borderLight,
            ),
          ),
      ],
    );
  }
}

/// Category colors from the concept (3.2): Tech — Tiffany,
/// Academic — amber, Idioms — pink.
class _CategoryTint {
  const _CategoryTint(this.soft, this.edge, this.text);

  final Color soft;
  final Color edge;
  final Color text;

  static _CategoryTint of(WordCategory category) => switch (category) {
    WordCategory.techCs => const _CategoryTint(
      AppColors.tiffanyBlueSoft,
      AppColors.tiffanyBlue,
      AppColors.tiffanyText,
    ),
    WordCategory.academic => const _CategoryTint(
      AppColors.amberSoft,
      AppColors.academicBar,
      AppColors.amberText,
    ),
    WordCategory.idioms => const _CategoryTint(
      AppColors.babyPinkSoft,
      AppColors.babyPink,
      AppColors.pinkText,
    ),
    WordCategory.general => const _CategoryTint(
      AppColors.surfaceMuted,
      AppColors.borderLight,
      AppColors.textSecondary,
    ),
  };
}
