import 'package:flutter/cupertino.dart';

import '../../../../core/widgets/app_page_scaffold.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      child: Center(child: const Text('@ Games Screen @')),
    );
  }
}
