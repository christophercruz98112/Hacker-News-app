import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';
import '../blocs/comments_provider.dart';
import '../models/item_model.dart';
import '../l10n/app_translations.dart';
import '../theme/app_colors.dart';

class Comment extends StatefulWidget {
  final int? depth;
  final int itemId;
  final Map<int, Future<ItemModel?>>? itemMap;
  final Translations translations;

  const Comment({
    super.key,
    required this.itemId,
    this.itemMap,
    this.depth,
    required this.translations,
  });

  @override
  State<Comment> createState() => _CommentState();
}

class _CommentState extends State<Comment> {
  // collapse = masque texte + enfants (tap sur l'en-tête).
  // Visible par défaut : un fil ne se lit pas en tapant chaque commentaire.
  bool _collapsed = false;
  // kidsExpanded = affiche les réponses enfants
  bool _kidsExpanded = false;
  bool _isTranslating = false;
  String? _translatedText;

  // Chaque widget Comment est imbriqué dans le padding de son parent :
  // l'indentation doit donc être un pas RELATIF par niveau, pas un cumul
  // absolu, sinon les fils profonds sont poussés hors de l'écran.
  static const double _indentStep = 12.0;
  static const int _maxIndentDepth = 6;

  static double _indentFor(int depth) =>
      (depth == 0 || depth > _maxIndentDepth) ? 0.0 : _indentStep;

  static const List<Color> _depthColors = [
    Color(0xFFFF6600),
    Color(0xFF58A6FF),
    Color(0xFF7EE787),
    Color(0xFFD2A8FF),
    Color(0xFFFF7B72),
    Color(0xFFFFA657),
    Color(0xFF79C0FF),
    Color(0xFFE8B4B8),
  ];

  @override
  void didUpdateWidget(Comment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.translations != widget.translations) {
      _translatedText = null;
      _isTranslating = false;
    }
  }

  // Déclenchée depuis le FutureBuilder une fois l'item disponible : au
  // premier build, le fetch de l'item vient peut-être seulement d'être
  // demandé au bloc.
  Future<void> _translateText(ItemModel item) async {
    if (_isTranslating || item.text.isEmpty) return;
    _isTranslating = true;
    try {
      final translated = await widget.translations.translateText(item.text);
      if (mounted) {
        setState(() {
          _translatedText = translated;
          _isTranslating = false;
        });
      }
    } catch (_) {
      _isTranslating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemMap = widget.itemMap;
    if (itemMap == null) return const SizedBox.shrink();

    final future = itemMap[widget.itemId];
    if (future == null) {
      // Chargement paresseux : l'item n'a pas encore été demandé (il vient
      // d'entrer à l'écran ou son parent vient d'être déplié).
      CommentsProvider.of(context).fetchItemWithComments(widget.itemId);
      return _buildSkeleton(context);
    }

    return FutureBuilder<ItemModel?>(
      future: future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return _buildSkeleton(context);

        final item = snapshot.data!;
        if (item.deleted || item.text.isEmpty) return const SizedBox.shrink();

        if (_translatedText == null && !_isTranslating) {
          _translateText(item);
        }

        final depth = widget.depth ?? 0;
        final depthColor = _depthColors[depth % _depthColors.length];
        final kids = item.kids ?? [];

        return _buildComment(context, item, depth, depthColor, kids);
      },
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shimmer =
        isDark ? const Color(0xFF30363D) : const Color(0xFFE1E4E8);
    final indent = _indentFor(widget.depth ?? 0);

    return Padding(
      padding: EdgeInsets.only(left: indent, bottom: 8),
      child: Container(
        padding: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: shimmer, width: 2)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                      color: shimmer, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 90,
                  height: 11,
                  decoration: BoxDecoration(
                      color: shimmer,
                      borderRadius: BorderRadius.circular(4)),
                ),
              ]),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                height: 11,
                decoration: BoxDecoration(
                    color: shimmer,
                    borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(height: 6),
              Container(
                width: 180,
                height: 11,
                decoration: BoxDecoration(
                    color: shimmer,
                    borderRadius: BorderRadius.circular(4)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComment(
    BuildContext context,
    ItemModel item,
    int depth,
    Color depthColor,
    List<int> kids,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = AppColors.textPrimary(isDark);
    final mutedColor = AppColors.textMuted(isDark);
    final linkColor = AppColors.link(isDark);
    final t = widget.translations;
    final indent = _indentFor(depth);
    final initial = item.by.isNotEmpty
        ? item.by[0].toUpperCase()
        : '?';

    return Padding(
      padding: EdgeInsets.only(left: indent, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Bloc commentaire ──────────────────────────────
          Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: depthColor, width: 2.5),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _collapsed = !_collapsed),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // En-tête : avatar + nom + temps + chevron
                      Row(
                        children: [
                          // Avatar
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: depthColor.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: depthColor.withValues(alpha: 0.5)),
                            ),
                            child: Center(
                              child: Text(
                                initial,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: depthColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Username
                          Flexible(
                            child: Text(
                              item.by,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: depthColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('•',
                              style: TextStyle(
                                  fontSize: 11, color: mutedColor)),
                          const SizedBox(width: 6),
                          Text(
                            t.timeAgo(item.time ?? 0),
                            style:
                                TextStyle(fontSize: 11, color: mutedColor),
                          ),
                          const Spacer(),
                          // Chevron collapse
                          AnimatedRotation(
                            turns: _collapsed ? 0.5 : 0,
                            duration:
                                const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.keyboard_arrow_up,
                              size: 18,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),

                      // Corps : texte + footer (masqué si collapsed)
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeInOut,
                        child: _collapsed
                            ? const SizedBox(width: double.infinity, height: 0)
                            : Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 6),
                                  // Texte HTML
                                  Html(
                                    data: _translatedText ?? item.text,
                                    style: {
                                      "body": Style(
                                        margin: Margins.zero,
                                        padding: HtmlPaddings.zero,
                                        fontSize: FontSize(14),
                                        color: textColor,
                                        lineHeight:
                                            const LineHeight(1.55),
                                      ),
                                      "a": Style(
                                        textDecoration:
                                            TextDecoration.none,
                                        color: linkColor,
                                      ),
                                      "p": Style(
                                        margin: Margins.only(
                                            bottom: 6),
                                      ),
                                    },
                                    onLinkTap:
                                        (url, attributes, element) async {
                                      if (url != null &&
                                          url.isNotEmpty) {
                                        final uri = Uri.parse(url);
                                        if (await canLaunchUrl(uri)) {
                                          await launchUrl(uri,
                                              mode: LaunchMode
                                                  .externalApplication);
                                        }
                                      }
                                    },
                                  ),

                                  // Footer : bouton voir réponses
                                  if (kids.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    GestureDetector(
                                      onTap: () => setState(() =>
                                          _kidsExpanded =
                                              !_kidsExpanded),
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(
                                                top: 4, bottom: 2),
                                        child: Row(
                                          mainAxisSize:
                                              MainAxisSize.min,
                                          children: [
                                            Icon(
                                              _kidsExpanded
                                                  ? Icons
                                                      .chat_bubble
                                                  : Icons
                                                      .chat_bubble_outline,
                                              size: 13,
                                              color: depthColor,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              '${kids.length} ${kids.length == 1 ? t.get('reply') : t.get('replies')}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight:
                                                    FontWeight.w500,
                                                color: depthColor,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            AnimatedRotation(
                                              turns: _kidsExpanded
                                                  ? 0.5
                                                  : 0,
                                              duration: const Duration(
                                                  milliseconds: 200),
                                              child: Icon(
                                                Icons
                                                    .keyboard_arrow_down,
                                                size: 14,
                                                color: depthColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ─── Enfants ──────────────────────────────────────
          if (!_collapsed && _kidsExpanded)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: kids
                    .map((kidId) => Comment(
                          key: ValueKey(kidId),
                          itemId: kidId,
                          itemMap: widget.itemMap,
                          depth: (widget.depth ?? 0) + 1,
                          translations: widget.translations,
                        ))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}
