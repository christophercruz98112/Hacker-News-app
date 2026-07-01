import 'package:flutter/material.dart';

class ArticleSkeletonLoader extends StatefulWidget {
  const ArticleSkeletonLoader({super.key});

  @override
  State<ArticleSkeletonLoader> createState() => _ArticleSkeletonLoaderState();
}

class _ArticleSkeletonLoaderState extends State<ArticleSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0D1117) : Colors.white;
    final base =
        isDark ? const Color(0xFF1C2128) : const Color(0xFFEAECEF);
    final highlight =
        isDark ? const Color(0xFF373D47) : const Color(0xFFF5F6F7);

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final c = Color.lerp(base, highlight, _anim.value)!;

        return Container(
          color: bg,
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Hero image ────────────────────────────
                _Box(w: double.infinity, h: 230, color: c, r: 0),

                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Site badge + lecture
                      Row(children: [
                        _Box(w: 72, h: 22, color: c, r: 11),
                        const SizedBox(width: 8),
                        _Box(w: 50, h: 14, color: c),
                        const Spacer(),
                        _Box(w: 38, h: 14, color: c),
                      ]),

                      const SizedBox(height: 16),

                      // Titre (3 lignes)
                      _Box(w: double.infinity, h: 22, color: c),
                      const SizedBox(height: 8),
                      _Box(w: double.infinity, h: 22, color: c),
                      const SizedBox(height: 8),
                      _Box(
                          w: MediaQuery.of(context).size.width * 0.62,
                          h: 22,
                          color: c),

                      const SizedBox(height: 18),

                      // Ligne auteur
                      Row(children: [
                        _Box(w: 36, h: 36, color: c, r: 18),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Box(w: 110, h: 13, color: c),
                            const SizedBox(height: 5),
                            _Box(w: 75, h: 11, color: c),
                          ],
                        ),
                        const Spacer(),
                        _Box(w: 68, h: 30, color: c, r: 15),
                      ]),

                      const SizedBox(height: 18),
                      Container(height: 1, color: c),
                      const SizedBox(height: 18),

                      // §1 – paragraphe
                      _paragraph(c, context, lastW: 0.78),

                      const SizedBox(height: 18),

                      // §2 – paragraphe
                      _paragraph(c, context, lastW: 0.55),

                      const SizedBox(height: 22),

                      // Image inline
                      _Box(w: double.infinity, h: 170, color: c, r: 8),
                      const SizedBox(height: 6),
                      _Box(w: 140, h: 11, color: c),

                      const SizedBox(height: 22),

                      // §3 – paragraphe
                      _paragraph(c, context, lastW: 0.68),

                      const SizedBox(height: 18),

                      // Citation block simulée
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(6),
                          border: Border(
                            left: BorderSide(color: c, width: 3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Box(w: double.infinity, h: 12, color: c),
                            const SizedBox(height: 6),
                            _Box(
                                w: MediaQuery.of(context).size.width *
                                    0.7,
                                h: 12,
                                color: c),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // §4 – paragraphe
                      _paragraph(c, context, lastW: 0.82),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _paragraph(Color c, BuildContext context, {required double lastW}) {
    final w = MediaQuery.of(context).size.width - 32;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Box(w: double.infinity, h: 13, color: c),
        const SizedBox(height: 6),
        _Box(w: double.infinity, h: 13, color: c),
        const SizedBox(height: 6),
        _Box(w: double.infinity, h: 13, color: c),
        const SizedBox(height: 6),
        _Box(w: w * lastW, h: 13, color: c),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  final double w, h;
  final Color color;
  final double r;

  const _Box({required this.w, required this.h, required this.color, this.r = 5});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }
}

// Kept for backward-compat if referenced elsewhere
class WebLoadingContainer extends StatelessWidget {
  final String? message;
  const WebLoadingContainer({super.key, this.message});

  @override
  Widget build(BuildContext context) => const ArticleSkeletonLoader();
}
