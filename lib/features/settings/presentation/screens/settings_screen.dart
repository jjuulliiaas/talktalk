import 'package:flutter/cupertino.dart';

import 'package:talktalk/core/widgets/app_page_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPageScaffold(
      child: Center(child: Text('/ Settings Screen /')),
    );
  }
}
