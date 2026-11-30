import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_radii.dart';
import 'package:talktalk/core/theme/app_spacing.dart';
import 'package:talktalk/core/theme/app_typography.dart';
import 'package:talktalk/core/widgets/app_page_scaffold.dart';
import 'package:talktalk/core/widgets/app_search_field.dart';
import 'package:talktalk/core/widgets/puffy_button.dart';
import 'package:talktalk/features/vocabulary/presentation/providers/words_provider.dart';
import 'package:talktalk/features/vocabulary/presentation/screens/new_word_sheet.dart';
import 'package:talktalk/features/vocabulary/presentation/widgets/vocabulary_header.dart';
import 'package:talktalk/features/vocabulary/presentation/widgets/word_card.dart';

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordsProvider>();
    final words = provider.words;
    final isLibraryEmpty =
        !provider.isLoading &&
        words.isEmpty &&
        provider.query.trim().isEmpty &&
        provider.category == null;

    return AppPageScaffold(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: VocabularyHeader(
              onAdd: isLibraryEmpty ? null : () => showNewWordSheet(context),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            sliver: SliverToBoxAdapter(
              child: AppSearchField(
                placeholder: 'Search words or idioms…',
                onChanged: provider.search,
              ),
            ),
          ),
          if (provider.isLoading && words.isEmpty)
            const SliverFillRemaining(
              child: Center(child: CupertinoActivityIndicator()),
            )
          else if (words.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyState(
                query: provider.query,
                showAddButton: isLibraryEmpty,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              sliver: SliverList.separated(
                itemCount: words.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.m),
                itemBuilder: (context, index) {
                  final word = words[index];
                  return Dismissible(
                    key: ValueKey(word.id),
                    direction: DismissDirection.endToStart,
                    background: const _DeleteBackground(),
                    onDismissed: (_) => provider.deleteWord(word),
                    child: WordCard(
                      word: word,
                      onFavorite: () => provider.toggleFavorite(word),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.query, required this.showAddButton});

  final String query;
  final bool showAddButton;

  @override
  Widget build(BuildContext context) {
    final text = query.trim().isEmpty
        ? 'Your library is empty'
        : 'No matches for «${query.trim()}»';

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          if (showAddButton) ...[
            const SizedBox(height: AppSpacing.l),
            PuffyButton(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              onPressed: () => showNewWordSheet(context),
              child: Text(
                '+ Add your first word',
                style: AppTypography.body.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.tiffanyText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pink "Delete" panel revealed by swiping a card left (design page 1).
class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.babyPink,
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: const [
          BoxShadow(color: AppColors.babyPinkShadow, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(CupertinoIcons.trash, color: AppColors.pinkText),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Delete',
            style: AppTypography.tabLabel.copyWith(
              fontSize: 14,
              color: AppColors.pinkText,
            ),
          ),
        ],
      ),
    );
  }
}
