import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../blocs/favorites_provider.dart';
import '../blocs/comments_provider.dart';
import '../theme/app_colors.dart';
import '../l10n/app_translations.dart';
import '../resources/repository.dart';
import '../models/item_model.dart';
import 'news_detail.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = context.watch<LocaleProvider>().t;
    final favorites = context.watch<FavoritesProvider>();

    return Scaffold(
      backgroundColor: AppColors.bg(isDark),
      appBar: AppBar(
        backgroundColor: AppColors.surface(isDark),
        title: Text(t.get('saved')),
      ),
      body: favorites.ids.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 64,
                    color: AppColors.textMuted(isDark),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.get('no_saved'),
                    style: TextStyle(
                      color: AppColors.textMuted(isDark),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.ids.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final id = favorites.ids.elementAt(index);
                return _FavoriteTile(
                  itemId: id,
                  isDark: isDark,
                  t: t,
                  onTap: () {
                    final bloc = CommentsProvider.of(context);
                    bloc.fetchItemWithComments(id);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            NewsDetail(key: ValueKey(id), itemId: id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class _FavoriteTile extends StatefulWidget {
  final int itemId;
  final bool isDark;
  final Translations t;
  final VoidCallback onTap;

  const _FavoriteTile({
    required this.itemId,
    required this.isDark,
    required this.t,
    required this.onTap,
  });

  @override
  State<_FavoriteTile> createState() => _FavoriteTileState();
}

class _FavoriteTileState extends State<_FavoriteTile> {
  late final Future<ItemModel?> _future;

  @override
  void initState() {
    super.initState();
    _future = Repository().fetchItem(widget.itemId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ItemModel?>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Card(
            child: SizedBox(
              height: 80,
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.orange,
                  strokeWidth: 2,
                ),
              ),
            ),
          );
        }

        final item = snapshot.data;
        if (item == null) return const SizedBox.shrink();

        return Card(
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary(widget.isDark),
                            height: 1.3,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.arrow_upward,
                                size: 14, color: AppColors.orange),
                            const SizedBox(width: 4),
                            Text(
                              '${item.score ?? 0}',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted(widget.isDark),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.chat_bubble_outline,
                                size: 14,
                                color: AppColors.textMuted(widget.isDark)),
                            const SizedBox(width: 4),
                            Text(
                              '${item.descendants ?? 0} ${widget.t.get('comments')}',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted(widget.isDark),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.bookmark,
                        color: AppColors.orange, size: 20),
                    onPressed: () =>
                        context.read<FavoritesProvider>().toggle(item.id),
                    tooltip: widget.t.get('unsave'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
