import 'package:flutter/cupertino.dart';
import 'package:talktalk/app/root_screen.dart';
import 'package:talktalk/core/theme/app_theme.dart';

void main() {
  runApp(const TalkTalkApp());
}

class TalkTalkApp extends StatelessWidget {
  const TalkTalkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      title: 'TalkTalk',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const RootScreen(),
    );
  }
}
