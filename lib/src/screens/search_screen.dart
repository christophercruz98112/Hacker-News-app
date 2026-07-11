import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../resources/search_api_provider.dart';
import '../theme/app_colors.dart';
import '../l10n/app_translations.dart';
import '../blocs/comments_provider.dart';
import 'news_detail.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _api = SearchApiProvider();
  final _controller = TextEditingController();
  List<SearchResult> _results = [];
  bool _loading = false;
  String _lastQuery = '';
  Timer? _debounce;
  // Numéro de séquence : une réponse lente pour une requête ancienne ne
  // doit pas écraser les résultats de la requête la plus récente.
  int _searchSeq = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    // Rafraîchit l'affichage du bouton « effacer » de l'AppBar.
    setState(() {});
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(query));
  }

  Future<void> _search(String query) async {
    if (query == _lastQuery) return;
    _lastQuery = query;
    final seq = ++_searchSeq;
    setState(() => _loading = true);
    try {
      final results = await _api.search(query);
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _results = [];
        _loading = false;
      });
    }
  }

  void _openStory(BuildContext context, int id) {
    final bloc = CommentsProvider.of(context);
    bloc.fetchItemWithComments(id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewsDetail(key: ValueKey(id), itemId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = context.watch<LocaleProvider>().t;

    return Scaffold(
      backgroundColor: AppColors.bg(isDark),
      appBar: AppBar(
        backgroundColor: AppColors.surface(isDark),
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: TextStyle(color: AppColors.textPrimary(isDark)),
          decoration: InputDecoration(
            hintText: t.get('search_hint'),
            hintStyle: TextStyle(color: AppColors.textMuted(isDark)),
            border: InputBorder.none,
          ),
          onChanged: _onQueryChanged,
          onSubmitted: (v) {
            _debounce?.cancel();
            _search(v.trim());
          },
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                setState(() {
                  _results = [];
                  _lastQuery = '';
                });
              },
            ),
        ],
      ),
      body: _buildBody(context, isDark, t),
    );
  }

  Widget _buildBody(BuildContext context, bool isDark, Translations t) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    }
    if (_results.isEmpty) {
      // État initial (invite) ou recherche sans résultat.
      final beforeFirstSearch = _lastQuery.isEmpty;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              beforeFirstSearch ? Icons.search : Icons.search_off,
              size: 56,
              color: AppColors.textMuted(isDark),
            ),
            const SizedBox(height: 16),
            Text(
              beforeFirstSearch
                  ? t.get('search_prompt')
                  : t.get('search_no_results'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted(isDark)),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final r = _results[index];
        return _SearchTile(
          result: r,
          isDark: isDark,
          t: t,
          onTap: () => _openStory(context, r.id),
        );
      },
    );
  }
}

class _SearchTile extends StatelessWidget {
  final SearchResult result;
  final bool isDark;
  final Translations t;
  final VoidCallback onTap;

  const _SearchTile({
    required this.result,
    required this.isDark,
    required this.t,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final mutedColor = AppColors.textMuted(isDark);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                result.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary(isDark),
                  height: 1.3,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (result.url != null) ...[
                const SizedBox(height: 6),
                Text(
                  Uri.tryParse(result.url!)?.host.replaceFirst('www.', '') ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.link(isDark),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.arrow_upward, size: 14, color: AppColors.orange),
                  const SizedBox(width: 4),
                  Text('${result.points}', style: TextStyle(fontSize: 12, color: mutedColor)),
                  const SizedBox(width: 14),
                  Icon(Icons.chat_bubble_outline, size: 14, color: mutedColor),
                  const SizedBox(width: 4),
                  Text(
                    '${result.numComments} ${t.get('comments')}',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                  const Spacer(),
                  Text(
                    t.timeAgo(result.createdAt),
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
