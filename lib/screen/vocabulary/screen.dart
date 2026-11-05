import 'package:flutter/cupertino.dart';

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Center(
          child: const Text('Vocabulary Screen')
      ),
    );
  }
}
