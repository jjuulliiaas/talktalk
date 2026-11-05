import 'package:flutter/cupertino.dart';

import '../../../../core/widgets/app_page_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      child: Center(child: const Text('/ Settings Screen /')),
    );
  }
}
