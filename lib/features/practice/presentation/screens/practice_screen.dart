import 'package:flutter/cupertino.dart';

import 'package:talktalk/core/widgets/app_page_scaffold.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPageScaffold(
      child: Center(child: Text('* Practice Screen *')),
    );
  }
}
