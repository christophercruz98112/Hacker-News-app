import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/item_model.dart';
import '../l10n/app_translations.dart';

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
  bool _isExpanded = false;
  bool _hasInit = false;
  String? _translatedText;

  static const List<Color> _depthColors = [
    Color(0xFFFF6600),
    Color(0xFF58A6FF),
    Color(0xFF7EE787),
    Color(0xFFD2A8FF),
    Color(0xFFFF7B72),
    Color(0xFFFFA657),
    Color(0xFF79C0FF),
    Color(0xFFA5D6FF),
  ];

  @override
  void initState() {
    super.initState();
    _translateText();
  }

  @override
  void didUpdateWidget(Comment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.translations != widget.translations) {
      _translatedText = null;
      _translateText();
    }
  }

  Future<void> _translateText() async {
    final item = widget.itemMap?[widget.itemId];
    if (item != null) {
      try {
        final itemData = await item;
        if (itemData != null && mounted) {
          final translated = await widget.translations.translateText(
            itemData.text,
          );
          if (mounted) {
            setState(() {
              _translatedText = translated;
            });
          }
        }
      } catch (e) {
        // Erreur de traduction, garder le texte original
      }
    }
  }

  void _initExpanded(ItemModel? item) {
    if (item == null) return;
    _isExpanded = (item.kids?.isEmpty ?? true);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.itemMap == null || !widget.itemMap!.containsKey(widget.itemId)) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? const Color(0xFFC9D1D9)
        : const Color(0xFF1F2328);
    final linkColor = isDark
        ? const Color(0xFF58A6FF)
        : const Color(0xFF1F6FEB);
    final mutedColor = isDark ? Colors.grey[500]! : Colors.grey[600]!;

    return FutureBuilder<ItemModel?>(
      future: widget.itemMap![widget.itemId],
      builder: (context, AsyncSnapshot<ItemModel?> snapshot) {
        if (!snapshot.hasData) {
          return Padding(
            padding: EdgeInsets.only(left: (widget.depth ?? 0) * 20.0),
            child: const SizedBox(
              height: 60,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          );
        }

        final item = snapshot.data!;
        if (item.deleted || item.text.isEmpty) {
          return const SizedBox.shrink();
        }

        if (!_hasInit && snapshot.hasData) {
          _hasInit = true;
          _initExpanded(snapshot.data);
        }

        final depthColor =
            _depthColors[(widget.depth ?? 0) % _depthColors.length];
        final kids = item.kids ?? [];
        final t = widget.translations;

        return AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _isExpanded ? 1 : 0.85,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _isExpanded
                          ? Colors.transparent
                          : (isDark
                                ? const Color(0xFF0D1117)
                                : const Color(0xFFF6F8FA)),
                      border: _isExpanded
                          ? null
                          : Border.all(
                              color: depthColor.withOpacity(0.3),
                              width: 1,
                            ),
                      borderRadius: _isExpanded
                          ? null
                          : BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: (widget.depth ?? 0) * 14.0,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: depthColor.withOpacity(0.6),
                              width: 2,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: depthColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item.by,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: depthColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    t.timeAgo(item.time ?? 0),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: mutedColor,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (kids.isNotEmpty)
                                    AnimatedRotation(
                                      turns: _isExpanded ? 0.25 : 0,
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      child: Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 20,
                                        color: depthColor,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (_isExpanded) ...[
                                Html(
                                  data: _translatedText ?? item.text,
                                  style: {
                                    "body": Style(
                                      margin: Margins.zero,
                                      padding: HtmlPaddings.zero,
                                      fontSize: FontSize(14),
                                      color: textColor,
                                      lineHeight: const LineHeight(1.5),
                                    ),
                                    "a": Style(
                                      textDecoration: TextDecoration.none,
                                      color: linkColor,
                                    ),
                                  },
                                  onLinkTap: (url, attributes, element) async {
                                    if (url != null && url.isNotEmpty) {
                                      final uri = Uri.parse(url);
                                      if (await canLaunchUrl(uri)) {
                                        await launchUrl(
                                          uri,
                                          mode: LaunchMode.externalApplication,
                                        );
                                      }
                                    }
                                  },
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${kids.length} ${kids.length == 1 ? t.get('reply') : t.get('replies')}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: depthColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ] else ...[
                                Text(
                                  '${kids.length} ${kids.length == 1 ? t.get('reply') : t.get('replies')} ${t.get('replies_hidden')}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: depthColor.withOpacity(0.6),
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (_isExpanded) ...[
                const SizedBox(height: 4),
                ...kids.map(
                  (kidId) => Comment(
                    itemId: kidId,
                    itemMap: widget.itemMap,
                    depth: (widget.depth ?? 0) + 1,
                    translations: widget.translations,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
