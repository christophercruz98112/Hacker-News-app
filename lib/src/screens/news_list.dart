import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../blocs/stories_bloc_provider.dart';
import '../widgets/news_list_tile.dart';
import '../theme/app_theme.dart';
import '../theme/app_colors.dart';
import '../l10n/app_translations.dart';
import 'about_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';

enum StoryType { top, newest, ask, show, jobs }

class NewsList extends StatefulWidget {
  const NewsList({super.key});

  @override
  State<NewsList> createState() => _NewsListState();
}

class _NewsListState extends State<NewsList> {
  int _currentIndex = 0;
  final List<StoryType> _storyTypes = StoryType.values;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchStories());
  }

  Future<void> _fetchStories({bool refresh = false}) {
    final bloc = StoriesProvider.of(context);
    switch (_storyTypes[_currentIndex]) {
      case StoryType.top:    return bloc.fetchTopIds(refresh: refresh);
      case StoryType.newest: return bloc.fetchNewIds(refresh: refresh);
      case StoryType.ask:    return bloc.fetchAskIds(refresh: refresh);
      case StoryType.show:   return bloc.fetchShowIds(refresh: refresh);
      case StoryType.jobs:   return bloc.fetchJobIds(refresh: refresh);
    }
  }

  void _onTabTapped(int index) {
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
      _fetchStories();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = StoriesProvider.of(context);
    final themeProvider = context.watch<AppThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final t = localeProvider.t;
    final isDark = themeProvider.themeMode == AppThemeMode.dark;

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.orange,
        // L'invalidation du cache est faite par le repository, uniquement
        // si l'API répond : hors-ligne, le cache local reste utilisable.
        onRefresh: () => _fetchStories(refresh: true),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.whatshot, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      _getTitle(t),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.search, size: 22),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.bookmark_border, size: 22),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 22),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  onSelected: (value) {
                    if (value == 'locale') {
                      localeProvider.toggleLocale();
                    } else if (value == 'theme') {
                      themeProvider.toggleTheme();
                    } else if (value == 'about') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AboutScreen()),
                      );
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'locale',
                      child: Row(children: [
                        const Icon(Icons.language, size: 20),
                        const SizedBox(width: 12),
                        Text(localeProvider.locale == AppLocale.fr
                            ? 'English'
                            : 'Français'),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'theme',
                      child: Row(children: [
                        Icon(isDark ? Icons.light_mode : Icons.dark_mode,
                            size: 20),
                        const SizedBox(width: 12),
                        Text(isDark ? t.get('light_mode') : t.get('dark_mode')),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'about',
                      child: Row(children: [
                        const Icon(Icons.person_outline, size: 20),
                        const SizedBox(width: 12),
                        Text(t.get('about_title')),
                      ]),
                    ),
                  ],
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: StreamBuilder<List<int>>(
                stream: bloc.topIds,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.data!.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.wifi_off_rounded,
                                size: 56,
                                color: AppColors.textMuted(isDark)),
                            const SizedBox(height: 16),
                            Text(
                              t.get('offline_no_cache'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textMuted(isDark),
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final ids = snapshot.data!;
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: EdgeInsets.only(
                          bottom: index == ids.length - 1 ? 0 : 12,
                        ),
                        child: NewsListTile(
                          key: ValueKey(
                            '${_storyTypes[_currentIndex]}_${ids[index]}_${localeProvider.locale}',
                          ),
                          itemId: ids[index],
                          locale: localeProvider.locale,
                        ),
                      ),
                      childCount: ids.length,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(isDark, t),
    );
  }

  String _getTitle(Translations t) {
    switch (_storyTypes[_currentIndex]) {
      case StoryType.top:    return t.get('top_news');
      case StoryType.newest: return t.get('newest');
      case StoryType.ask:    return t.get('ask_hn');
      case StoryType.show:   return t.get('show_hn');
      case StoryType.jobs:   return t.get('jobs');
    }
  }

  Widget _buildBottomNavBar(bool isDark, Translations t) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        border: Border(top: BorderSide(color: AppColors.border(isDark))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.trending_up,  t.get('top_news'), isDark),
              _buildNavItem(1, Icons.fiber_new,    t.get('newest'),   isDark),
              _buildNavItem(2, Icons.help_outline, t.get('ask_hn'),   isDark),
              _buildNavItem(3, Icons.visibility,   t.get('show_hn'),  isDark),
              _buildNavItem(4, Icons.work_outline, t.get('jobs'),     isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, bool isDark) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => _onTabTapped(index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.orange.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22,
                color: isSelected ? AppColors.orange : AppColors.textMuted(isDark)),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.orange : AppColors.textMuted(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
