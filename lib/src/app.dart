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
      child: Consumer2<AppThemeProvider, LocaleProvider>(
        builder: (context, themeProvider, localeProvider, child) {
          return CommentsProvider(
            child: StoriesProvider(
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                title: localeProvider.t.get('app_title'),
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeProvider.flutterThemeMode,
                home: const NewsList(),
                onGenerateRoute: routes,
              ),
            ),
          );
        },
      ),
    );
  }

  Route routes(RouteSettings settings) {
    if (settings.name == '/') {
      return MaterialPageRoute(
        builder: (context) {
          final storiesBloc = StoriesProvider.of(context);
          storiesBloc.fetchTopIds();
          return const NewsList();
        },
      );
    } else {
      return MaterialPageRoute(
        builder: (context) {
          final commentsBloc = CommentsProvider.of(context);
          final int itemId = int.parse(settings.name!.replaceFirst('/', ''));
          commentsBloc.fetchItemWithComments(itemId);
          return NewsDetail(key: key, itemId: itemId);
        },
      );
    }
  }
}
