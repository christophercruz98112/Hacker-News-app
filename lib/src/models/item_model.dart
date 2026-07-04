import 'dart:convert';
import 'package:html_unescape/html_unescape.dart';

final unescape = HtmlUnescape();

// L'API HN renvoie parfois url = "" (chaine vide) pour les offres d'emploi
// dont le contenu est dans le champ `text`. On normalise en null pour que
// les tests `url != null` restent fiables.
String? _cleanUrl(dynamic value) {
  final url = value as String?;
  if (url == null || url.trim().isEmpty) return null;
  return url;
}

class ItemModel{
  final int id;
  final bool deleted;
  final String? type;
  final String by;
  final int? time;
  final String text;
  final bool dead;
  final int? parent;
  final int? poll;
  final List<int>? kids;
  final String? url;
  final int? score;
  final String title;
  final List<int>? parts;
  final int? descendants;

  ItemModel.fromJson(Map<String, dynamic> parsedJson):
        id = parsedJson['id'],
        deleted = parsedJson['deleted'] ?? false,
        type = parsedJson['type'],
        by = parsedJson['by'] ?? '',
        time = parsedJson['time'],
        text = unescape.convert(parsedJson['text'] as String? ?? ''),
        dead = parsedJson['dead'] ?? false,
        parent = parsedJson['parent'],
        poll = parsedJson['poll'],
        kids = (parsedJson['kids'] as List<dynamic>?) ?.map((e) => e as int).toList(),
        url = _cleanUrl(parsedJson['url']),
        score = parsedJson['score'],
        title = unescape.convert(parsedJson['title'] as String? ?? 'No title'),

      parts = (parsedJson['parts'] as List<dynamic>?) ?.map((e) => e as int).toList(),
        descendants = parsedJson['descendants'];

  ItemModel.fromDb(Map<String, dynamic> parsedJson):
        id = parsedJson['id'],
        deleted= parsedJson['deleted'] == 1,
        type = parsedJson['type'],
        by = parsedJson['by'] ?? '',
        time = parsedJson['time'],
        text = parsedJson['text'] ?? '',
        dead = parsedJson['dead'] == 1,
        parent = parsedJson['parent'],
        poll = parsedJson['poll'],
        kids = parsedJson['kids'] != null ? List<int>.from(jsonDecode(parsedJson['kids'])) : [],
        url = _cleanUrl(parsedJson['url']),
        score = parsedJson['score'],
        title = parsedJson['title'] ?? '',
        parts = parsedJson['parts'] != null ? List<int>.from(jsonDecode(parsedJson['parts'])) : [],
        descendants = parsedJson['descendants'] ?? 0;

  Map<String, dynamic> toMap(){
    return <String, dynamic>{
      "id": id,
      "deleted": deleted ? 1 :0,
      "type": type,
      "by": by,
      "time": time,
      "text": text,
      "dead": dead ? 1 :0,
      "parent": parent,
      "poll": poll,
      "kids": jsonEncode(kids ?? []),
      "url": url,
      "score": score,
      "title": title,
      "parts": jsonEncode(parts ?? []),
      "descendants": descendants,
    };
  }
}