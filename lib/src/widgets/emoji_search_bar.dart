import 'package:flutter/material.dart';

import 'emoji_keyboard_theme.dart';

/// Search field shown at the top of the keyboard, styled to match the
/// Material You pill search bar used in Gboard.
class EmojiSearchBar extends StatefulWidget {
  const EmojiSearchBar({
    super.key,
    required this.onChanged,
    required this.theme,
    this.hintText = 'Search emoji',
  });

  final ValueChanged<String> onChanged;
  final EmojiKeyboardTheme theme;
  final String hintText;

  @override
  State<EmojiSearchBar> createState() => _EmojiSearchBarState();
}

class _EmojiSearchBarState extends State<EmojiSearchBar> {
  late final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Gboard-native search bar background colours.
    final bgColor = widget.theme.searchBarColor ??
        (isDark ? const Color(0xFF2D2D2D) : const Color(0xFFE3E3E3));

    final hintColor = isDark
        ? const Color(0xFF9AA0A6)
        : const Color(0xFF5F6368);

    final iconColor = isDark
        ? const Color(0xFF9AA0A6)
        : const Color(0xFF5F6368);

    return Padding(
      // Gboard uses ~10dp vertical and ~12dp horizontal padding.
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: cs.onSurface,
          fontSize: 15,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: bgColor,
          hintText: widget.hintText,
          hintStyle: widget.theme.searchHintStyle ??
              theme.textTheme.bodyMedium?.copyWith(
                color: hintColor,
                fontSize: 15,
              ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: iconColor,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 36,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (_, val, __) => val.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: Icon(Icons.cancel, size: 18, color: iconColor),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      _controller.clear();
                      widget.onChanged('');
                    },
                  ),
          ),
          // Full pill shape matching Material You / Gboard.
          border: OutlineInputBorder(
            borderRadius: widget.theme.searchBarBorderRadius ??
                BorderRadius.circular(100),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: widget.theme.searchBarBorderRadius ??
                BorderRadius.circular(100),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: widget.theme.searchBarBorderRadius ??
                BorderRadius.circular(100),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 8,
          ),
          isDense: true,
        ),
      ),
    );
  }
}
