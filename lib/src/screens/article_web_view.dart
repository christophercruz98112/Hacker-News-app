import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../widgets/web_loading_container.dart' show ArticleSkeletonLoader;

class ArticleWebView extends StatefulWidget {
  final String url;
  final String languageCode;

  /// Charge la page traduite d'office quand la langue est le français.
  /// À désactiver pour les pages interactives (candidatures, logins, OAuth…)
  /// que le proxy translate.goog casse via CORS — la bascule de l'AppBar
  /// reste disponible pour traduire ponctuellement à la lecture.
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

  // La traduction par proxy est incompatible avec les sites derrière
  // Cloudflare : leur challenge anti-bot ne peut pas s'exécuter depuis
  // l'origine *.translate.goog (SecurityError sur replaceState) et la
  // page reste blanche. D'où la bascule traduit/original dans l'AppBar.
  late bool _translateEnabled =
      widget.translate && widget.languageCode == 'fr';

  @override
  void initState() {
    super.initState();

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
      ..loadRequest(Uri.parse(_currentUrl()));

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

  String _currentUrl() =>
      _translateEnabled ? _buildTranslatedUrl(widget.url) : widget.url;

  /// Construit directement l'URL *.translate.goog (hôte : « - » doublés puis
  /// « . » remplacés par « - »). L'ancien point d'entrée
  /// translate.google.com/translate redirige certes en curl, mais sert une
  /// page blanche (anti-bot/consentement) dans une WebView Android.
  String _buildTranslatedUrl(String url) {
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

  void _reload() {
    setState(() {
      _failed = false;
      _isLoading = true;
    });
    controller.loadRequest(Uri.parse(_currentUrl()));
  }

  void _toggleTranslate() {
    setState(() => _translateEnabled = !_translateEnabled);
    _reload();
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
            onPressed: _reload,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Réessayer'),
          ),
          if (_translateEnabled) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _toggleTranslate,
              icon: const Icon(Icons.translate, size: 18),
              label: const Text('Ouvrir sans traduction'),
            ),
          ],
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
            // Bascule traduit/original : indispensable pour les sites où le
            // proxy de traduction ne peut pas fonctionner (Cloudflare,
            // paywalls...) et pour traduire à la demande les offres d'emploi
            // (ouvertes en original pour que la candidature fonctionne).
            if (widget.languageCode == 'fr')
              IconButton(
                icon: Icon(
                  Icons.translate,
                  size: 22,
                  color: _translateEnabled
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                tooltip: _translateEnabled
                    ? 'Voir la version originale'
                    : 'Traduire en français',
                onPressed: _toggleTranslate,
              ),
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
