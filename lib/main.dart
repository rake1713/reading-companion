import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/env.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/account/about_screen.dart';
import 'package:reading_tracker/features/account/auth_model.dart';
import 'package:reading_tracker/features/account/fake_auth_repository.dart';
import 'package:reading_tracker/features/account/login_screen.dart';
import 'package:reading_tracker/features/account/settings_model.dart';
import 'package:reading_tracker/features/account/settings_screen.dart';
import 'package:reading_tracker/features/account/welcome_screen.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_detail_screen.dart';
import 'package:reading_tracker/features/books/book_repository.dart';
import 'package:reading_tracker/features/books/http_book_repository.dart';
import 'package:reading_tracker/features/books/books_cache.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/books_screen.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';
import 'package:reading_tracker/features/shelf/entry_details_screen.dart';
import 'package:reading_tracker/features/shelf/entry_form_screen.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/shelf_repository.dart';
import 'package:reading_tracker/features/shelf/http_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final welcomeSeen = await prefs.getBool('welcomeSeen') ?? false;
  final status = await prefs.getString('statusFilter');
  final avatar = await prefs.getString('avatarPath');

  const store = SecureStore();
  final token = await store.readToken();
  final auth = AuthModel(FakeAuthRepository(), store, signedIn: token != null);

  final BookRepository books = Env.useFakes
      ? FakeBookRepository()
      : HttpBookRepository(ApiClient(host: Env.booksHost), const BooksCache());
  final ShelfRepository shelf = Env.useFakes
      ? FakeShelfRepository()
      : HttpShelfRepository(
          ApiClient(host: Env.host, store: store, onUnauthorized: auth.expire),
          store,
        );

  final last = await books.lastSaved();
  final recent = await prefs.getStringList('recentSearches') ?? const [];
  final booksModel = BooksModel(
    books,
    query: last?.query ?? '',
    items: last?.items ?? const [],
    recent: recent,
    onRecentChanged: (list) => prefs.setStringList('recentSearches', list),
  );
  final shelfModel = startShelf(shelf, signedIn: token != null);
  final settings = SettingsModel(
    prefs,
    dark: dark,
    welcomeSeen: welcomeSeen,
    status: ReadingStatus.values.asNameMap()[status],
    avatarPath: avatar,
  );

  auth.addListener(() {
    if (auth.signedIn) return;
    booksModel.forget();
    shelfModel.clear();
    settings.clearAvatar();
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: booksModel),
        ChangeNotifierProvider.value(value: shelfModel),
      ],
      child: const App(),
    ),
  );
}

ShelfModel startShelf(ShelfRepository repo, {required bool signedIn}) {
  final model = ShelfModel(repo);
  if (signedIn) model.load();
  return model;
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel?>();
    final dark = settings?.dark ?? false;
    final welcomeSeen = settings?.welcomeSeen ?? true;
    final signedIn = context.watch<AuthModel>().signedIn;
    return MaterialApp(
      key: ValueKey((signedIn, welcomeSeen)),
      title: 'Reading',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      home: !welcomeSeen
          ? const WelcomeScreen()
          : signedIn
          ? const BooksScreen()
          : const LoginScreen(),
      routes: {
        Routes.book: (context) => BookDetailScreen(
          book: ModalRoute.of(context)?.settings.arguments as Book,
        ),
        Routes.shelf: (_) => const ShelfScreen(),
        Routes.entry: (context) => EntryFormScreen(
          entry: ModalRoute.of(context)?.settings.arguments as ShelfEntry,
        ),
        Routes.entryDetails: (context) => EntryDetailsScreen(
          entry: ModalRoute.of(context)?.settings.arguments as ShelfEntry,
        ),
        Routes.settings: (_) => const SettingsScreen(),
        Routes.about: (_) => const AboutScreen(),
      },
    );
  }
}
