import 'emoji_category.dart';

/// Represents a single emoji with its metadata for display and search.
///
/// All instances in the built-in dataset are compile-time constants.
class Emoji {
  /// The Unicode character(s) that compose this emoji.
  final String char;

  /// The canonical English name (e.g. "grinning face").
  final String name;

  /// English search keywords including the name tokens.
  final List<String> keywords;

  /// The category this emoji belongs to.
  final EmojiCategory category;

  /// Whether this emoji supports skin-tone modifier variants
  /// (Unicode fitzpatrick modifiers U+1F3FB–U+1F3FF).
  final bool hasSkinTone;

  const Emoji({
    required this.char,
    required this.name,
    required this.keywords,
    required this.category,
    this.hasSkinTone = false,
  });

  /// Returns the six skin-tone variants of this emoji (original + 5 modifiers).
  ///
  /// Returns only `[this]` if [hasSkinTone] is false.
  List<Emoji> get skinToneVariants {
    if (!hasSkinTone) return [this];
    const modifiers = [
      '',
      '\u{1F3FB}', // 🏻 light
      '\u{1F3FC}', // 🏼 medium-light
      '\u{1F3FD}', // 🏽 medium
      '\u{1F3FE}', // 🏾 medium-dark
      '\u{1F3FF}', // 🏿 dark
    ];
    return modifiers
        .map((mod) => Emoji(
              char: '$char$mod',
              name: name,
              keywords: keywords,
              category: category,
              hasSkinTone: false,
            ))
        .toList(growable: false);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Emoji && other.char == char;

  @override
  int get hashCode => char.hashCode;

  @override
  String toString() => 'Emoji($char, $name)';
}
