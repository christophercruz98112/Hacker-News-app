import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../widgets/web_loading_container.dart' show ArticleSkeletonLoader;

class ArticleWebView extends StatefulWidget {
  final String url;
  final String languageCode;

  /// Route la page par Google Translate quand la langue est le français.
  /// À désactiver pour les pages interactives (candidatures, logins, OAuth…)
  /// que le proxy translate.goog casse via CORS.
  final bool translate;

  const ArticleWebView({
    super.key,
    required this.url,
    required this.languageCode,
    this.translate = true,
  });

  @override
  State<ArticleWebView> createState() => _ArticleWebViewState();
}

class _ArticleWebViewState extends State<ArticleWebView> {
  late final WebViewController controller;
  bool _isLoading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();

    final targetUrl = _buildTranslatedUrl(
      widget.url,
      widget.languageCode,
    );

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
              _failed = false;
            });
          },
          onPageFinished: (String url) {
            setState(() => _isLoading = false);
          },
          onWebResourceError: (WebResourceError error) {
            // Seul un échec de la page principale justifie l'écran d'erreur ;
            // une image ou un iframe cassé ne doit pas tout masquer.
            if (error.isForMainFrame ?? true) {
              setState(() {
                _isLoading = false;
                _failed = true;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(targetUrl));

    // Active les champs d'upload de fichier (<input type="file">) dans la
    // WebView Android — indispensable pour joindre un CV à une candidature.
    if (controller.platform is AndroidWebViewController) {
      (controller.platform as AndroidWebViewController)
          .setOnShowFileSelector(_pickFiles);
    }
  }

  Future<List<String>> _pickFiles(FileSelectorParams params) async {
    final allowMultiple = params.mode == FileSelectorMode.openMultiple;
    final result = await FilePicker.pickFiles(
      allowMultiple: allowMultiple,
    );
    if (result == null) return const [];
    return result.files
        .where((f) => f.path != null)
        .map((f) => Uri.file(f.path!).toString())
        .toList();
  }

  /// Construit directement l'URL *.translate.goog (hôte : « - » doublés puis
  /// « . » remplacés par « - »). L'ancien point d'entrée
  /// translate.google.com/translate redirige certes en curl, mais sert une
  /// page blanche (anti-bot/consentement) dans une WebView Android.
  String _buildTranslatedUrl(String url, String lang) {
    if (!widget.translate || lang != 'fr') return url;
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return url;
    final host = uri.host.replaceAll('-', '--').replaceAll('.', '-');
    return uri.replace(
      scheme: 'https',
      host: '$host.translate.goog',
      queryParameters: {
        ...uri.queryParameters,
        '_x_tr_sl': 'en',
        '_x_tr_tl': 'fr',
        '_x_tr_hl': 'fr',
        if (uri.scheme == 'http') '_x_tr_sch': 'http',
      },
    ).toString();
  }

  Future<void> _openExternally() async {
    final uri = Uri.parse(widget.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _retry() {
    setState(() {
      _failed = false;
      _isLoading = true;
    });
    controller.loadRequest(
      Uri.parse(_buildTranslatedUrl(widget.url, widget.languageCode)),
    );
  }

  Widget _buildErrorView() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: 56,
            color: isDark ? const Color(0xFF8B949E) : const Color(0xFF6E7781),
          ),
          const SizedBox(height: 16),
          const Text(
            'Impossible de charger la page',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _retry,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Réessayer'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _openExternally,
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Ouvrir dans le navigateur'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Le bouton retour remonte l'historique de la WebView avant de
    // fermer l'écran (sinon impossible de revenir d'un lien suivi).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await controller.canGoBack()) {
          await controller.goBack();
        } else {
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Article"),
          actions: [
            IconButton(
              icon: const Icon(Icons.open_in_new, size: 22),
              tooltip: 'Ouvrir dans le navigateur',
              onPressed: _openExternally,
            ),
          ],
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: controller),
            if (_failed)
              Positioned.fill(child: _buildErrorView())
            else if (_isLoading)
              const Positioned.fill(child: ArticleSkeletonLoader()),
          ],
        ),
      ),
    );
  }
}
