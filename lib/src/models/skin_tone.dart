/// The fitzpatrick skin-tone modifier applied to a supported emoji.
enum SkinTone {
  none,
  light,
  mediumLight,
  medium,
  mediumDark,
  dark;

  /// The Unicode modifier character for this tone.
  ///
  /// Returns an empty string for [SkinTone.none].
  String get modifier => switch (this) {
        SkinTone.none => '',
        SkinTone.light => '\u{1F3FB}',
        SkinTone.mediumLight => '\u{1F3FC}',
        SkinTone.medium => '\u{1F3FD}',
        SkinTone.mediumDark => '\u{1F3FE}',
        SkinTone.dark => '\u{1F3FF}',
      };

  /// Human-readable label for accessibility.
  String get label => switch (this) {
        SkinTone.none => 'Default',
        SkinTone.light => 'Light',
        SkinTone.mediumLight => 'Medium-Light',
        SkinTone.medium => 'Medium',
        SkinTone.mediumDark => 'Medium-Dark',
        SkinTone.dark => 'Dark',
      };
}
