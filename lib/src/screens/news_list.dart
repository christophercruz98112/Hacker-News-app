import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../blocs/stories_bloc_provider.dart';
import '../widgets/news_list_tile.dart';
import '../theme/app_theme.dart';
import '../l10n/app_translations.dart';
import 'about_screen.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchStories();
    });
  }

  void _fetchStories() {
    final bloc = StoriesProvider.of(context);
    switch (_storyTypes[_currentIndex]) {
      case StoryType.top:
        bloc.fetchTopIds();
        break;
      case StoryType.newest:
        bloc.fetchNewIds();
        break;
      case StoryType.ask:
        bloc.fetchAskIds();
        break;
      case StoryType.show:
        bloc.fetchShowIds();
        break;
      case StoryType.jobs:
        bloc.fetchJobIds();
        break;
    }
  }

  void _onTabTapped(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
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
        color: const Color(0xFFFF6600),
        onRefresh: () async {
          await bloc.clearCache();
          _fetchStories();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6600),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.whatshot,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(_getTitle(t)),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_outline, size: 22),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                ),

                IconButton(
                  icon: Text(
                    localeProvider.locale == AppLocale.fr ? 'FR' : 'EN',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  onPressed: () => localeProvider.toggleLocale(),
                ),
                IconButton(
                  icon: Icon(
                    isDark ? Icons.light_mode : Icons.dark_mode,
                    size: 22,
                  ),
                  onPressed: () => themeProvider.toggleTheme(),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: StreamBuilder<List<int>>(
                stream: bloc.topIds,
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child:
                            snapshot.connectionState == ConnectionState.waiting
                            ? const CircularProgressIndicator()
                            : Text(t.get('loading')),
                      ),
                    );
                  }
                  final ids = snapshot.data!;
                  return SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return Padding(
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
                      );
                    }, childCount: ids.length),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(isDark),
    );
  }

  String _getTitle(Translations t) {
    switch (_storyTypes[_currentIndex]) {
      case StoryType.top:
        return t.get('top_news');
      case StoryType.newest:
        return t.get('newest');
      case StoryType.ask:
        return t.get('ask_hn');
      case StoryType.show:
        return t.get('show_hn');
      case StoryType.jobs:
        return t.get('jobs');
    }
  }

  Widget _buildBottomNavBar(bool isDark) {
    final t = context.read<LocaleProvider>().t;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF30363D) : const Color(0xFFD0D7DE),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.trending_up, t.get('top_news'), isDark),
              _buildNavItem(1, Icons.fiber_new, t.get('newest'), isDark),
              _buildNavItem(2, Icons.help_outline, t.get('ask_hn'), isDark),
              _buildNavItem(3, Icons.visibility, t.get('show_hn'), isDark),
              _buildNavItem(4, Icons.work_outline, t.get('jobs'), isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, bool isDark) {
    final isSelected = _currentIndex == index;
    final activeColor = const Color(0xFFFF6600);
    final inactiveColor = isDark
        ? const Color(0xFF8B949E)
        : const Color(0xFF57606A);

    return InkWell(
      onTap: () => _onTabTapped(index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
