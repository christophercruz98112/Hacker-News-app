import 'package:flutter/material.dart';
import 'package:translator/translator.dart';

enum AppLocale { fr, en }

class Translations {
  final AppLocale locale;
  final GoogleTranslator _translator = GoogleTranslator();

  // Cache pour les traductions
  static final Map<String, String> _cache = {};

  Translations(this.locale);

  String getLanguageCode() {
    return locale == AppLocale.fr ? 'fr' : 'en';
  }

  bool get shouldTranslate => locale == AppLocale.fr;

  Future<String> translateText(String text) async {
    if (text.isEmpty) return text;
    if (!shouldTranslate) return text;

    // Vérifier le cache
    if (_cache.containsKey(text)) {
      return _cache[text]!;
    }

    try {
      final translation = await _translator.translate(
        text,
        from: 'en',
        to: 'fr',
      );
      _cache[text] = translation.text;
      return translation.text;
    } catch (e) {
      return text;
    }
  }

  static const Map<AppLocale, Map<String, String>> _translations = {
    AppLocale.fr: {
      'app_title': 'Hacker News',
      'loading': 'Chargement...',
      'refresh': 'Actualiser',
      'top_news': 'Tendances',
      'points': 'points',
      'comments': 'commentaires',
      'comment': 'commentaire',
      'replies': 'réponses',
      'reply': 'réponse',
      'replies_hidden': 'réponses masquées',
      'story': 'Article',
      'discussion': 'Discussion',
      'no_comments': 'Aucun commentaire',
      'ago': 'il y a',
      'seconds': 's',
      'minutes': 'm',
      'hours': 'h',
      'days': 'j',
      'error': 'Erreur',
      'could_not_load': 'Impossible de charger',
      'deleted': 'Supprimé',
      'dark_mode': 'Mode sombre',
      'light_mode': 'Mode clair',
      'open_link': 'Ouvrir le lien',
      'newest': 'Récent',
      'ask_hn': 'Ask HN',
      'show_hn': 'Show HN',
      'jobs': 'Emplois',
      'read_full_article': 'Lire l\'article complet',
      'view_job': 'Voir l\'offre / Postuler',
      'about_title': 'À propos',
      'about_name': 'Séraphin KABORE',
      'about_role': 'Développeur Flutter & Full-Stack',
      'about_version': 'Version',
      'about_description':
          'Un lecteur Hacker News rapide et épuré, open source, '
          'avec traduction française intégrée.',
      'about_section_app': 'Application',
      'about_section_dev': 'Développeur',
      'about_download_apk': 'Télécharger l\'APK',
      'about_source_code': 'Code source',
      'about_license': 'Licence',
      'about_footer': 'Fait avec Flutter',
      'offline_no_cache': 'Hors ligne · Aucun cache disponible\nTirez pour réessayer',
      'search': 'Rechercher',
      'search_hint': 'Chercher un article...',
      'search_no_results': 'Aucun résultat',
      'search_prompt': 'Recherchez parmi les articles\nde Hacker News',
      'saved': 'Sauvegardés',
      'no_saved': 'Aucun article sauvegardé',
      'share': 'Partager',
      'save': 'Sauvegarder',
      'unsave': 'Retirer',
      'about_email_copied': 'Adresse e-mail copiée',
    },
    AppLocale.en: {
      'app_title': 'Hacker News',
      'loading': 'Loading...',
      'refresh': 'Refresh',
      'top_news': 'Top News',
      'points': 'points',
      'comments': 'comments',
      'comment': 'comment',
      'replies': 'replies',
      'reply': 'reply',
      'replies_hidden': 'hidden',
      'story': 'Story',
      'discussion': 'Discussion',
      'no_comments': 'No comments',
      'ago': 'ago',
      'seconds': 's',
      'minutes': 'm',
      'hours': 'h',
      'days': 'd',
      'error': 'Error',
      'could_not_load': 'Could not load',
      'deleted': 'Deleted',
      'dark_mode': 'Dark mode',
      'light_mode': 'Light mode',
      'open_link': 'Open link',
      'newest': 'Newest',
      'ask_hn': 'Ask HN',
      'show_hn': 'Show HN',
      'jobs': 'Jobs',
      'read_full_article': 'Read full article',
      'view_job': 'View job / Apply',
      'about_title': 'About',
      'about_name': 'Séraphin KABORE',
      'about_role': 'Flutter & Full-Stack Developer',
      'about_version': 'Version',
      'about_description':
          'A fast, clean, open-source Hacker News reader '
          'with built-in translation.',
      'about_section_app': 'App',
      'about_section_dev': 'Developer',
      'about_download_apk': 'Download APK',
      'about_source_code': 'Source code',
      'about_license': 'License',
      'about_footer': 'Made with Flutter',
      'offline_no_cache': 'Offline · No cache available\nPull to retry',
      'search': 'Search',
      'search_hint': 'Search articles...',
      'search_no_results': 'No results',
      'search_prompt': 'Search Hacker News\nstories',
      'saved': 'Saved',
      'no_saved': 'No saved articles',
      'share': 'Share',
      'save': 'Save',
      'unsave': 'Remove',
      'about_email_copied': 'Email address copied',
    },
  };

  String translate(String key) {
    return _translations[locale]?[key] ?? key;
  }

  String get(String key) {
    return _translations[locale]?[key] ??
        _translations[AppLocale.en]?[key] ??
        key;
  }

  String timeAgo(int timestamp) {
    if (timestamp <= 0) return '';
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final diff = now - timestamp;

    String unit;
    int value;

    if (diff < 60) {
      value = diff;
      unit = translate('seconds');
    } else if (diff < 3600) {
      value = diff ~/ 60;
      unit = translate('minutes');
    } else if (diff < 86400) {
      value = diff ~/ 3600;
      unit = translate('hours');
    } else {
      value = diff ~/ 86400;
      unit = translate('days');
    }

    // « il y a 20m » en français, « 20m ago » en anglais.
    return locale == AppLocale.fr
        ? '${translate('ago')} $value$unit'
        : '$value$unit ${translate('ago')}';
  }
}

class LocaleProvider extends ChangeNotifier {
  AppLocale _locale = AppLocale.fr;
  late Translations _translations = Translations(_locale);

  AppLocale get locale => _locale;
  Translations get t => _translations;

  void setLocale(AppLocale locale) {
    _locale = locale;
    _translations = Translations(locale);
    // Vider le cache quand on change de langue
    Translations._cache.clear();
    notifyListeners();
  }

  void toggleLocale() {
    setLocale(_locale == AppLocale.fr ? AppLocale.en : AppLocale.fr);
  }
}
