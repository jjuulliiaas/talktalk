import 'package:flutter/cupertino.dart';

import '../../../../core/widgets/app_page_scaffold.dart';
import '../widgets/vocabulary_header.dart';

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
