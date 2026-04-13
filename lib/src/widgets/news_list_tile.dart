import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/item_model.dart';
import '../blocs/stories_bloc_provider.dart';
import '../widgets/loading_container.dart';
import '../l10n/app_translations.dart';

class NewsListTile extends StatefulWidget {
  final int itemId;
  final AppLocale locale;

  const NewsListTile({required this.itemId, required this.locale, super.key});

  @override
  State<NewsListTile> createState() => _NewsListTileState();
}

class _NewsListTileState extends State<NewsListTile> {
  String? _translatedTitle;

  @override
  void didUpdateWidget(NewsListTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locale != widget.locale) {
      setState(() {
        _translatedTitle = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = StoriesProvider.of(context);

    return StreamBuilder<Map<int, Future<ItemModel?>>>(
      stream: bloc.items,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          bloc.fetchItem(widget.itemId);
          return const LoadingContainer();
        }

        final itemMap = snapshot.data!;
        final itemFuture = itemMap[widget.itemId];

        if (itemFuture == null) {
          bloc.fetchItem(widget.itemId);
          return const LoadingContainer();
        }

        return FutureBuilder<ItemModel?>(
          future: itemFuture,
          builder: (context, itemSnapshot) {
            if (itemSnapshot.connectionState != ConnectionState.done) {
              return const LoadingContainer();
            }

            if (itemSnapshot.data == null) {
              return const SizedBox(
                height: 96.0,
                child: Center(child: Text('Could not load item.')),
              );
            }

            // Relancer la traduction si la langue a changé
            if (_translatedTitle == null) {
              final t = context.read<LocaleProvider>().t;
              t.translateText(itemSnapshot.data!.title).then((translated) {
                if (mounted) {
                  setState(() {
                    _translatedTitle = translated;
                  });
                }
              });
            }

            return buildTile(context, itemSnapshot.data!);
          },
        );
      },
    );
  }

  Widget buildTile(BuildContext context, ItemModel item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? const Color(0xFFF0F6FC)
        : const Color(0xFF1F2328);
    final mutedColor = isDark
        ? const Color(0xFF8B949E)
        : const Color(0xFF57606A);
    final linkColor = isDark
        ? const Color(0xFF58A6FF)
        : const Color(0xFF1F6FEB);

    final t = context.read<LocaleProvider>().t;
    final title = _translatedTitle ?? item.title;

    return Card(
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, '/${item.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  height: 1.3,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              // Ajouter après le titre
              if (item.type == 'ask')
                _buildBadge('Ask HN', const Color(0xFF7EE787))
              else if (item.type == 'show')
                _buildBadge('Show HN', const Color(0xFF58A6FF))
              else if (item.type == 'job')
                _buildBadge('Job', const Color(0xFFFFA657)),
              const SizedBox(height: 12),
              if (item.url != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Icon(Icons.link, size: 14, color: linkColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _extractDomain(item.url!),
                          style: TextStyle(fontSize: 12, color: linkColor),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  _buildStat(
                    Icons.arrow_upward,
                    '${item.score ?? 0}',
                    const Color(0xFFFF6600),
                    mutedColor,
                  ),
                  const SizedBox(width: 16),
                  _buildStat(
                    Icons.chat_bubble_outline,
                    '${item.descendants ?? 0} ${t.get('comments')}',
                    mutedColor,
                    mutedColor,
                  ),
                  const Spacer(),
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: _getTimeAgoColor(item.time ?? 0, isDark),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    t.timeAgo(item.time ?? 0),
                    style: TextStyle(
                      fontSize: 12,
                      color: _getTimeAgoColor(item.time ?? 0, isDark),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Widget _buildStat(
    IconData icon,
    String value,
    Color iconColor,
    Color textColor,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    );
  }

  String _extractDomain(String url) {
    try {
      return Uri.parse(url).host.replaceFirst('www.', '');
    } catch (e) {
      return url;
    }
  }

  Color _getTimeAgoColor(int timestamp, bool isDark) {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final diff = now - timestamp;
    if (diff < 3600) return const Color(0xFFFF6600);
    if (diff < 86400)
      return isDark ? const Color(0xFFF0F6FC) : const Color(0xFF1F2328);
    return isDark ? const Color(0xFF6E7681) : const Color(0xFF57606A);
  }
}