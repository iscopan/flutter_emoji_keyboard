import '../models/emoji.dart';

/// Filters [emojis] by [query] using English keywords.
///
/// If [langKeywords] is provided (loaded from a language asset), keywords
/// in that language are also searched. English keywords always apply.
List<Emoji> searchEmojis(
  List<Emoji> emojis,
  String query, {
  Map<String, List<String>>? langKeywords,
}) {
  final q = query.toLowerCase().trim();
  if (q.isEmpty) return emojis;

  return emojis.where((emoji) {
    // Match against English name and keywords
    if (emoji.name.toLowerCase().contains(q)) return true;
    if (emoji.keywords.any((k) => k.toLowerCase().contains(q))) return true;
    // Match against localized keywords if available
    final lk = langKeywords?[emoji.char];
    if (lk != null && lk.any((k) => k.toLowerCase().contains(q))) return true;
    return false;
  }).toList(growable: false);
}
