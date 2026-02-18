import 'package:flutter/material.dart';

/// Visual configuration for [EmojiKeyboard].
///
/// All fields are optional; unset values fall back to the current
/// [Theme] so the keyboard integrates naturally with any app theme.
@immutable
class EmojiKeyboardTheme {
  const EmojiKeyboardTheme({
    this.backgroundColor,
    this.categoryBarColor,
    this.searchBarColor,
    this.searchBarBorderRadius,
    this.activeTabColor,
    this.inactiveTabColor,
    this.categoryLabelStyle,
    this.searchHintStyle,
    this.emojiSize = 28,
    this.emojiCellSize = 44,
    this.columnCount = 8,
    this.skinToneIndicatorColor,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(16)),
  });

  /// Background of the keyboard panel.
  final Color? backgroundColor;

  /// Background of the category tab bar.
  final Color? categoryBarColor;

  /// Background colour of the search field.
  final Color? searchBarColor;

  /// Border radius of the search field. Defaults to a pill shape.
  final BorderRadius? searchBarBorderRadius;

  /// Colour of the active category icon.
  final Color? activeTabColor;

  /// Colour of inactive category icons.
  final Color? inactiveTabColor;

  /// Text style for the category sticky header label.
  final TextStyle? categoryLabelStyle;

  /// Text style for the search bar hint text.
  final TextStyle? searchHintStyle;

  /// Font size of the emoji glyph inside each cell.
  final double emojiSize;

  /// Size (width & height) of each emoji tap target.
  final double emojiCellSize;

  /// Number of emoji columns in the grid.
  final int columnCount;

  /// Colour of the small dot that indicates skin-tone support.
  final Color? skinToneIndicatorColor;

  /// Border radius of the entire keyboard panel.
  final BorderRadius borderRadius;

  /// Creates a copy with the given fields replaced.
  EmojiKeyboardTheme copyWith({
    Color? backgroundColor,
    Color? categoryBarColor,
    Color? searchBarColor,
    BorderRadius? searchBarBorderRadius,
    Color? activeTabColor,
    Color? inactiveTabColor,
    TextStyle? categoryLabelStyle,
    TextStyle? searchHintStyle,
    double? emojiSize,
    double? emojiCellSize,
    int? columnCount,
    Color? skinToneIndicatorColor,
    BorderRadius? borderRadius,
  }) {
    return EmojiKeyboardTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      categoryBarColor: categoryBarColor ?? this.categoryBarColor,
      searchBarColor: searchBarColor ?? this.searchBarColor,
      searchBarBorderRadius:
          searchBarBorderRadius ?? this.searchBarBorderRadius,
      activeTabColor: activeTabColor ?? this.activeTabColor,
      inactiveTabColor: inactiveTabColor ?? this.inactiveTabColor,
      categoryLabelStyle: categoryLabelStyle ?? this.categoryLabelStyle,
      searchHintStyle: searchHintStyle ?? this.searchHintStyle,
      emojiSize: emojiSize ?? this.emojiSize,
      emojiCellSize: emojiCellSize ?? this.emojiCellSize,
      columnCount: columnCount ?? this.columnCount,
      skinToneIndicatorColor:
          skinToneIndicatorColor ?? this.skinToneIndicatorColor,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }
}
