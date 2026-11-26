import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:talktalk/features/vocabulary/presentation/providers/words_provider.dart';
import 'package:talktalk/main.dart';

import 'fakes/fake_word_repository.dart';

void main() {
  testWidgets('app opens on the empty vocabulary screen', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WordsProvider(FakeWordRepository())..load(),
        child: const TalkTalkApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Vocabulary'), findsOneWidget);
    expect(find.text('Your library is empty'), findsOneWidget);
  });
}
