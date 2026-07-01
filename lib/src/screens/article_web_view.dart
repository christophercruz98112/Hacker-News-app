import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../widgets/web_loading_container.dart' show ArticleSkeletonLoader;

class ArticleWebView extends StatefulWidget {
  final String url;
  final String languageCode;

  const ArticleWebView({
    super.key,
    required this.url,
    required this.languageCode,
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

    final translatedUrl = _buildTranslatedUrl(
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
      ..loadRequest(Uri.parse(translatedUrl));
  }

  String _buildTranslatedUrl(String url, String lang) {
    if (lang == 'fr') {
      return "https://translate.google.com/translate?sl=en&tl=fr&u=${Uri.encodeComponent(url)}";
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Article")),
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