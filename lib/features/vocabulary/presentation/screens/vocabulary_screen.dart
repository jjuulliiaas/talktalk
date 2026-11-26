import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_spacing.dart';
import 'package:talktalk/core/theme/app_typography.dart';
import 'package:talktalk/core/widgets/app_page_scaffold.dart';
import 'package:talktalk/core/widgets/app_search_field.dart';
import 'package:talktalk/features/vocabulary/presentation/providers/words_provider.dart';
import 'package:talktalk/features/vocabulary/presentation/widgets/vocabulary_header.dart';
import 'package:talktalk/features/vocabulary/presentation/widgets/word_card.dart';

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordsProvider>();
    final words = provider.words;

    return AppPageScaffold(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: VocabularyHeader(onAdd: () {})),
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
              child: _EmptyState(query: provider.query),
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
                  return WordCard(
                    word: word,
                    onFavorite: () => provider.toggleFavorite(word),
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
  const _EmptyState({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final text = query.trim().isEmpty
        ? 'Your library is empty'
        : 'No matches for «${query.trim()}»';

    return Center(
      child: Text(
        text,
        style: AppTypography.body.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
