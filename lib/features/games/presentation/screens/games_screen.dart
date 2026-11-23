import 'package:flutter/cupertino.dart';

import 'package:talktalk/core/widgets/app_page_scaffold.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPageScaffold(
      child: Center(child: Text('@ Games Screen @')),
    );
  }
}
