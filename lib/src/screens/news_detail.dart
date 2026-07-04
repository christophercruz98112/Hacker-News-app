import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart' show Share;
import 'package:url_launcher/url_launcher.dart';
import '../blocs/comments_provider.dart';
import '../blocs/favorites_provider.dart';
import '../models/item_model.dart';
import '../widgets/comment.dart';
import '../widgets/loading_container.dart';
import '../l10n/app_translations.dart';
import '../theme/app_colors.dart';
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
  bool _isTranslating = false;
  String? _translatedText;
  bool _isTranslatingText = false;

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

            if (_translatedTitle == null && !_isTranslating) {
              _isTranslating = true;
              t.translateText(itemSnapshot.data!.title).then((translated) {
                if (mounted) {
                  setState(() {
                    _translatedTitle = translated;
                    _isTranslating = false;
                  });
                }
              });
            }

            final bodyText = itemSnapshot.data!.text;
            if (bodyText.isNotEmpty &&
                _translatedText == null &&
                !_isTranslatingText) {
              _isTranslatingText = true;
              t.translateText(bodyText).then((translated) {
                if (mounted) {
                  setState(() {
                    _translatedText = translated;
                    _isTranslatingText = false;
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
    final favorites = context.watch<FavoritesProvider>();
    final isFav = favorites.isFavorite(item.id);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text(t.get('story')),
          actions: [
            if (item.url != null)
              IconButton(
                icon: const Icon(Icons.share, size: 22),
                tooltip: t.get('share'),
                onPressed: () => Share.share(item.url!),
              ),
            IconButton(
              icon: Icon(
                isFav ? Icons.bookmark : Icons.bookmark_border,
                size: 22,
                color: isFav ? AppColors.orange : null,
              ),
              tooltip: isFav ? t.get('unsave') : t.get('save'),
              onPressed: () => favorites.toggle(item.id),
            ),
          ],
        ),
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
                    color: AppColors.textPrimary(isDark),
                    height: 1.3,
                  ),
                ),
                if (item.url != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.link, size: 14, color: AppColors.link(isDark)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _extractDomain(item.url!),
                          style: TextStyle(
                              fontSize: 12, color: AppColors.link(isDark)),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  children: [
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
                            color: AppColors.textMuted(isDark),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.by,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted(isDark),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildMeta(
                      Icons.access_time,
                      t.timeAgo(item.time ?? 0),
                      AppColors.textMuted(isDark),
                    ),
                    _buildMeta(
                      Icons.arrow_upward,
                      '${item.score ?? 0} ${t.get('points')}',
                      AppColors.textMuted(isDark),
                    ),
                    _buildMeta(
                      Icons.chat_bubble_outline,
                      '${item.descendants ?? 0} ${t.get('comments')}',
                      AppColors.textMuted(isDark),
                    ),
                  ],
                ),

                if (item.text.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildBodyText(item, isDark),
                ],

                const SizedBox(height: 16),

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
                              // Une candidature est un flux interactif : on ne
                              // passe pas par le proxy de traduction qui le casse.
                              translate: item.type != 'job',
                            ),
                          ),
                        );
                      },
                      icon: Icon(
                        item.type == 'job'
                            ? Icons.open_in_new
                            : Icons.open_in_browser,
                        size: 18,
                      ),
                      label: Text(item.type == 'job'
                          ? t.get('view_job')
                          : t.get('read_full_article')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.link(isDark),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),

                // Les jobs n'ont pas de fil de discussion — on masque la
                // section "Discussion" vide qui laissait croire à un bug.
                if (item.type != 'job') ...[
                  const SizedBox(height: 16),
                  Divider(color: AppColors.border(isDark)),
                  const SizedBox(height: 16),
                  Text(
                    t.get('discussion'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary(isDark),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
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

  Widget _buildBodyText(ItemModel item, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border(isDark)),
      ),
      child: Html(
        data: _translatedText ?? item.text,
        style: {
          "body": Style(
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
            fontSize: FontSize(15),
            color: AppColors.textPrimary(isDark),
            lineHeight: const LineHeight(1.55),
          ),
          "a": Style(
            textDecoration: TextDecoration.underline,
            color: AppColors.link(isDark),
          ),
          "p": Style(margin: Margins.only(bottom: 10)),
        },
        onLinkTap: (url, attributes, element) => _launchUrl(url),
      ),
    );
  }

  Future<void> _launchUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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
