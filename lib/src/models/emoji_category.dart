/// The category (group) an emoji belongs to, following the Unicode standard
/// groupings used by emoji keyboards on all major platforms.
enum EmojiCategory {
  recent,
  smileys,
  people,
  animals,
  food,
  travel,
  activities,
  objects,
  symbols,
  flags;

  /// Human-readable label shown in the keyboard UI.
  String get label => switch (this) {
        EmojiCategory.recent => 'Recent',
        EmojiCategory.smileys => 'Smileys & Emotion',
        EmojiCategory.people => 'People & Body',
        EmojiCategory.animals => 'Animals & Nature',
        EmojiCategory.food => 'Food & Drink',
        EmojiCategory.travel => 'Travel & Places',
        EmojiCategory.activities => 'Activities',
        EmojiCategory.objects => 'Objects',
        EmojiCategory.symbols => 'Symbols',
        EmojiCategory.flags => 'Flags',
      };

  /// Emoji icon representative of this category, shown in the tab bar.
  String get icon => switch (this) {
        EmojiCategory.recent => '🕐',
        EmojiCategory.smileys => '😀',
        EmojiCategory.people => '👋',
        EmojiCategory.animals => '🐶',
        EmojiCategory.food => '🍕',
        EmojiCategory.travel => '✈️',
        EmojiCategory.activities => '⚽',
        EmojiCategory.objects => '💡',
        EmojiCategory.symbols => '❤️',
        EmojiCategory.flags => '🏳️',
      };
}
