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
            setState(() => _isLoading = true);
          },
          onPageFinished: (String url) {
            setState(() => _isLoading = false);
          },
          onWebResourceError: (WebResourceError error) {
            setState(() => _isLoading = false);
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

  String _buildTranslatedUrl(String url, String lang) {
    if (widget.translate && lang == 'fr') {
      return "https://translate.google.com/translate?sl=en&tl=fr&u=${Uri.encodeComponent(url)}";
    }
    return url;
  }

  Future<void> _openExternally() async {
    final uri = Uri.parse(widget.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          if (_isLoading)
            const Positioned.fill(child: ArticleSkeletonLoader()),
        ],
      ),
    );
  }
}
