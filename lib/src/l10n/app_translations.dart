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
      'app_title': 'Actualités HN',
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
    },
    AppLocale.en: {
      'app_title': 'HN News',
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
    final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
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

    return '$value$unit ${translate('ago')}';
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
