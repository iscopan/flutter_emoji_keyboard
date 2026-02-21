import 'package:flutter/material.dart';

/// Visual configuration for [EmojiKeyboard].
///
/// Defaults are tuned to match the native Android Gboard emoji keyboard
/// in both light and dark mode. All fields are optional; unset values
/// fall back to the ambient [Theme] so the widget integrates naturally
/// with any app theme.
@immutable
class EmojiKeyboardTheme {
  const EmojiKeyboardTheme({
    this.backgroundColor,
    this.categoryBarColor,
    this.searchBarColor,
    this.searchBarBorderRadius,
    this.activeTabColor,
    this.inactiveTabColor,
    this.indicatorColor,
    this.categoryLabelStyle,
    this.searchHintStyle,
    this.emojiSize = 28,
    this.emojiCellSize = 42,
    this.columnCount = 8,
    this.skinToneIndicatorColor,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(16)),
    this.showDeleteButton = true,
    this.tabBarHeight = 50,
  });

  /// Background of the keyboard panel.
  final Color? backgroundColor;

  /// Background of the bottom category tab bar.
  ///
  /// Defaults to a slightly elevated surface matching Gboard's bottom strip.
  final Color? categoryBarColor;

  /// Background colour of the search field.
  final Color? searchBarColor;

  /// Border radius of the search field. Defaults to a full pill shape.
  final BorderRadius? searchBarBorderRadius;

  /// Colour of the active (selected) category icon.
  final Color? activeTabColor;

  /// Colour of unselected category icons.
  final Color? inactiveTabColor;

  /// Colour of the sliding indicator bar below the active category icon.
  ///
  /// Falls back to [activeTabColor], then to the theme's primary colour.
  final Color? indicatorColor;

  /// Text style for the category sticky header label inside the grid.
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

  /// Whether to show a backspace / delete button at the right of the tab bar.
  ///
  /// The delete button only fires if an [EmojiKeyboard.onBackspace] callback
  /// is provided. Defaults to `true`.
  final bool showDeleteButton;

  /// Height of the bottom category tab bar in logical pixels. Defaults to 50.
  final double tabBarHeight;

  /// Creates a copy with the given fields replaced.
  EmojiKeyboardTheme copyWith({
    Color? backgroundColor,
    Color? categoryBarColor,
    Color? searchBarColor,
    BorderRadius? searchBarBorderRadius,
    Color? activeTabColor,
    Color? inactiveTabColor,
    Color? indicatorColor,
    TextStyle? categoryLabelStyle,
    TextStyle? searchHintStyle,
    double? emojiSize,
    double? emojiCellSize,
    int? columnCount,
    Color? skinToneIndicatorColor,
    BorderRadius? borderRadius,
    bool? showDeleteButton,
    double? tabBarHeight,
  }) {
    return EmojiKeyboardTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      categoryBarColor: categoryBarColor ?? this.categoryBarColor,
      searchBarColor: searchBarColor ?? this.searchBarColor,
      searchBarBorderRadius:
          searchBarBorderRadius ?? this.searchBarBorderRadius,
      activeTabColor: activeTabColor ?? this.activeTabColor,
      inactiveTabColor: inactiveTabColor ?? this.inactiveTabColor,
      indicatorColor: indicatorColor ?? this.indicatorColor,
      categoryLabelStyle: categoryLabelStyle ?? this.categoryLabelStyle,
      searchHintStyle: searchHintStyle ?? this.searchHintStyle,
      emojiSize: emojiSize ?? this.emojiSize,
      emojiCellSize: emojiCellSize ?? this.emojiCellSize,
      columnCount: columnCount ?? this.columnCount,
      skinToneIndicatorColor:
          skinToneIndicatorColor ?? this.skinToneIndicatorColor,
      borderRadius: borderRadius ?? this.borderRadius,
      showDeleteButton: showDeleteButton ?? this.showDeleteButton,
      tabBarHeight: tabBarHeight ?? this.tabBarHeight,
    );
  }
}
