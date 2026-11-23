import 'package:flutter/cupertino.dart';

import 'package:talktalk/core/widgets/app_page_scaffold.dart';
import 'package:talktalk/features/vocabulary/presentation/widgets/vocabulary_header.dart';

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      child: CustomScrollView(
        slivers: [SliverToBoxAdapter(child: VocabularyHeader(onAdd: () {}))],
      ),
    );
  }
}
