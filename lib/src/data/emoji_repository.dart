import '../models/emoji.dart';
import '../models/emoji_category.dart';
import 'emoji_data.g.dart';

/// Provides fast, indexed access to the built-in emoji dataset.
class EmojiRepository {
  EmojiRepository._();

  static final EmojiRepository instance = EmojiRepository._();

  late final Map<EmojiCategory, List<Emoji>> _byCategory = () {
    final map = <EmojiCategory, List<Emoji>>{};
    for (final e in kAllEmojis) {
      map.putIfAbsent(e.category, () => []).add(e);
    }
    return map;
  }();

  /// All emojis for [category], in Unicode standard order.
  List<Emoji> byCategory(EmojiCategory category) =>
      _byCategory[category] ?? const [];

  /// All categories that have at least one emoji.
  List<EmojiCategory> get categories =>
      EmojiCategory.values
          .where((c) => c != EmojiCategory.recent && byCategory(c).isNotEmpty)
          .toList(growable: false);

  /// All emojis in the dataset.
  List<Emoji> get all => kAllEmojis;
}
