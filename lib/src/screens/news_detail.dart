import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../blocs/comments_provider.dart';
import '../models/item_model.dart';
import '../widgets/comment.dart';
import '../widgets/loading_container.dart';
import '../l10n/app_translations.dart';
import 'user_profile.dart';
import 'article_web_view.dart';

class NewsDetail extends StatefulWidget {
  final int? itemId;
  const NewsDetail({required super.key, this.itemId});

  @override
  State<NewsDetail> createState() => _NewsDetailState();
}

class _NewsDetailState extends State<NewsDetail> {
  String? _translatedTitle;

  @override
  Widget build(BuildContext context) {
    final bloc = CommentsProvider.of(context);
    final t = context.watch<LocaleProvider>().t;

    return Scaffold(body: buildBody(bloc, t));
  }

  Widget buildBody(CommentsBloc bloc, Translations t) {
    return StreamBuilder<Map<int, Future<ItemModel?>>>(
      stream: bloc.itemWithComments,
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.containsKey(widget.itemId)) {
          return const Center(child: LoadingContainer());
        }

        final itemFuture = snapshot.data![widget.itemId];
        return FutureBuilder<ItemModel?>(
          future: itemFuture,
          builder: (context, itemSnapshot) {
            if (!itemSnapshot.hasData) {
              return const Center(child: LoadingContainer());
            }

            // Lancer la traduction du titre
            if (_translatedTitle == null) {
              t.translateText(itemSnapshot.data!.title).then((translated) {
                if (mounted) {
                  setState(() {
                    _translatedTitle = translated;
                  });
                }
              });
            }

            return buildContent(itemSnapshot.data!, snapshot.data!, t);
          },
        );
      },
    );
  }

  Widget buildContent(
      ItemModel item,
      Map<int, Future<ItemModel?>> itemMap,
      Translations t,
      ) {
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

    return CustomScrollView(
      slivers: [
        SliverAppBar(floating: true, title: Text(t.get('story'))),
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _translatedTitle ?? item.title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    height: 1.3,
                  ),
                ),
                if (item.url != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.link, size: 14, color: linkColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _extractDomain(item.url!),
                          style: TextStyle(fontSize: 12, color: linkColor),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  children: [
                    // Auteur cliquable
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                UserProfileScreen(username: item.by),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 16,
                            color: mutedColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.by,
                            style: TextStyle(
                              fontSize: 13,
                              color: mutedColor,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildMeta(
                      Icons.access_time,
                      t.timeAgo(item.time ?? 0),
                      mutedColor,
                    ),
                    _buildMeta(
                      Icons.arrow_upward,
                      '${item.score ?? 0} ${t.get('points')}',
                      mutedColor,
                    ),
                    _buildMeta(
                      Icons.chat_bubble_outline,
                      '${item.descendants ?? 0} ${t.get('comments')}',
                      mutedColor,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Bouton "Lire l'intégralité de l'article"
                if (item.url != null)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ArticleWebView(
                              url: item.url!,
                              languageCode: t.getLanguageCode(),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.open_in_browser, size: 18),
                      label: Text(t.get('read_full_article')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: linkColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                Divider(
                  color: isDark
                      ? const Color(0xFF30363D)
                      : const Color(0xFFD0D7DE),
                ),
                const SizedBox(height: 16),
                Text(
                  t.get('discussion'),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            if (item.kids == null || index >= item.kids!.length) return null;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Comment(
                itemId: item.kids![index],
                itemMap: itemMap,
                depth: 0,
                translations: t,
              ),
            );
          }, childCount: item.kids?.length ?? 0),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }

  Widget _buildMeta(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 13, color: color)),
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
}