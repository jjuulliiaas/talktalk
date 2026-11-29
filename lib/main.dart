import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:talktalk/app/root_screen.dart';
import 'package:talktalk/core/database/app_database.dart';
import 'package:talktalk/core/storage/api_key_storage.dart';
import 'package:talktalk/core/theme/app_theme.dart';
import 'package:talktalk/features/vocabulary/data/datasources/magic_fill/gemini_remote_datasource.dart';
import 'package:talktalk/features/vocabulary/data/datasources/word_local_datasource.dart';
import 'package:talktalk/features/vocabulary/data/repositories/word_repository_impl.dart';
import 'package:talktalk/features/vocabulary/domain/repositories/word_repository.dart';
import 'package:talktalk/features/vocabulary/presentation/providers/words_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = await openAppDatabase();
  final ApiKeyStorage keyStorage = SecureApiKeyStorage();
  final WordRepository repository = WordRepositoryImpl(
    local: WordLocalDataSource(db),
    gemini: GeminiRemoteDataSource(http.Client()),
    keyStorage: keyStorage,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiKeyStorage>.value(value: keyStorage),
        Provider<WordRepository>.value(value: repository),
        ChangeNotifierProvider(
          create: (_) => WordsProvider(repository)..load(),
        ),
      ],
      child: const TalkTalkApp(),
    ),
  );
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
