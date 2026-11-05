import 'package:flutter/cupertino.dart';

import '../../../../core/widgets/app_page_scaffold.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      child: Center(child: const Text('* Practice Screen *')),
    );
  }
}
