import 'package:flutter/material.dart';

import '../controller/emoji_keyboard_controller.dart';
import '../data/emoji_repository.dart';
import '../models/emoji.dart';
import '../models/emoji_category.dart';
import 'category_tab_bar.dart';
import 'emoji_grid.dart';
import 'emoji_keyboard_theme.dart';
import 'emoji_search_bar.dart';

/// A fully customizable emoji keyboard widget.
///
/// ## Basic usage
/// ```dart
/// EmojiKeyboard(
///   onEmojiSelected: (emoji) => controller.text += emoji,
/// )
/// ```
///
/// ## With a specific locale
/// First declare the asset in your `pubspec.yaml`:
/// ```yaml
/// flutter:
///   assets:
///     - packages/flutter_emoji_keyboard/assets/es.json
/// ```
/// Then pass the locale code:
/// ```dart
/// EmojiKeyboard(
///   locale: 'es',
///   onEmojiSelected: (emoji) => controller.text += emoji,
/// )
/// ```
class EmojiKeyboard extends StatefulWidget {
  const EmojiKeyboard({
    super.key,
    required this.onEmojiSelected,
    this.controller,
    this.theme = const EmojiKeyboardTheme(),
    this.locale,
    this.height = 320,
    this.searchHintText = 'Search emoji',
    this.showSearchBar = true,
    this.showCategoryBar = true,
  });

  /// Called with the resolved emoji character every time the user taps one.
  final ValueChanged<String> onEmojiSelected;

  /// Optional external controller. If not provided, an internal one is used.
  final EmojiKeyboardController? controller;

  /// Visual configuration. Defaults to a theme-adaptive style.
  final EmojiKeyboardTheme theme;

  /// IETF language tag for localised keyword search (e.g. `'es'`, `'zh'`).
  ///
  /// Requires the corresponding asset to be declared in `pubspec.yaml`:
  /// ```yaml
  /// flutter:
  ///   assets:
  ///     - packages/flutter_emoji_keyboard/assets/es.json
  /// ```
  final String? locale;

  /// Height of the keyboard panel. Defaults to 320.
  final double height;

  /// Placeholder text inside the search bar.
  final String searchHintText;

  /// Whether to show the search bar. Defaults to true.
  final bool showSearchBar;

  /// Whether to show the category tab bar. Defaults to true.
  final bool showCategoryBar;

  @override
  State<EmojiKeyboard> createState() => _EmojiKeyboardState();
}

class _EmojiKeyboardState extends State<EmojiKeyboard> {
  late EmojiKeyboardController _ctrl;
  bool _ownsController = false;
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _ctrl = widget.controller!;
    } else {
      _ctrl = EmojiKeyboardController(locale: widget.locale);
      _ownsController = true;
    }
    _ctrl.addListener(_onControllerChange);
    _ctrl.init();
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onControllerChange);
    if (_ownsController) _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onControllerChange() {
    if (mounted) setState(() {});
  }

  void _onEmojiTap(String char) {
    widget.onEmojiSelected(char);
    _ctrl.recordUsed(char);
  }

  void _onEmojiLongPress(String char) {
    widget.onEmojiSelected(char);
    _ctrl.recordUsed(char);
  }

  void _onCategoryTap(int index) {
    _ctrl.selectCategory(index);
    _scrollCtrl.jumpTo(0);
  }

  /// Builds the section map for [EmojiGrid].
  ///
  /// When searching: single "results" section, no header shown.
  /// When browsing: one section per category.
  Map<EmojiCategory, List<Emoji>> _buildSections() {
    if (_ctrl.query.isNotEmpty) {
      return {EmojiCategory.recent: _ctrl.visibleEmojis};
    }
    final cat = _ctrl.activeCategory;
    if (cat == EmojiCategory.recent) {
      return {EmojiCategory.recent: _ctrl.visibleEmojis};
    }
    return {cat: EmojiRepository.instance.byCategory(cat)};
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = widget.theme.backgroundColor ?? cs.surface;

    if (!_ctrl.isInitialized) {
      return SizedBox(
        height: widget.height,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final sections = _buildSections();

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: widget.theme.borderRadius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (widget.showSearchBar)
            EmojiSearchBar(
              onChanged: _ctrl.setQuery,
              theme: widget.theme,
              hintText: widget.searchHintText,
            ),
          if (widget.showCategoryBar && _ctrl.query.isEmpty)
            CategoryTabBar(
              categories: _ctrl.categories,
              activeIndex: _ctrl.categoryIndex,
              onTap: _onCategoryTap,
              theme: widget.theme,
            ),
          Expanded(
            child: EmojiGrid(
              sections: sections,
              onEmojiTap: _onEmojiTap,
              onEmojiLongPress: _onEmojiLongPress,
              resolveChar: _ctrl.resolveChar,
              theme: widget.theme,
              scrollController: _scrollCtrl,
            ),
          ),
        ],
      ),
    );
  }
}
