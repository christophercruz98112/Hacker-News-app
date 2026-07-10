import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/news_list.dart';
import 'blocs/stories_bloc_provider.dart';
import 'screens/news_detail.dart';
import 'blocs/comments_provider.dart';
import 'blocs/favorites_provider.dart';
import 'theme/app_theme.dart';
import 'l10n/app_translations.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider()..load(),
        ),
      ],
      // Les providers de blocs vivent AU-DESSUS du Consumer2 : un changement
      // de thème ou de langue ne doit pas recréer les blocs (refetch complet,
      // perte du scroll, streams jamais fermés).
      child: CommentsProvider(
        child: StoriesProvider(
          child: Consumer2<AppThemeProvider, LocaleProvider>(
            builder: (context, themeProvider, localeProvider, child) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: localeProvider.t.get('app_title'),
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeProvider.flutterThemeMode,
                home: const NewsList(),
                onGenerateRoute: routes,
              );
            },
          ),
        ),
      ),
    );
  }

  Route routes(RouteSettings settings) {
    final itemId = int.tryParse(settings.name?.replaceFirst('/', '') ?? '');
    if (itemId == null) {
      return MaterialPageRoute(
        builder: (context) {
          final storiesBloc = StoriesProvider.of(context);
          storiesBloc.fetchTopIds();
          return const NewsList();
        },
      );
    }
    return MaterialPageRoute(
      builder: (context) {
        final commentsBloc = CommentsProvider.of(context);
        commentsBloc.fetchItemWithComments(itemId);
        return NewsDetail(key: ValueKey(itemId), itemId: itemId);
      },
    );
  }
}
