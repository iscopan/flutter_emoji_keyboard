import 'package:flutter/material.dart';

import 'emoji_keyboard_theme.dart';

/// Search field shown at the top of the keyboard.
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
    final bgColor =
        widget.theme.searchBarColor ?? cs.surfaceContainerHighest;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        style: theme.textTheme.bodyMedium,
        decoration: InputDecoration(
          filled: true,
          fillColor: bgColor,
          hintText: widget.hintText,
          hintStyle: widget.theme.searchHintStyle ??
              theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurface.withAlpha(128),
              ),
          prefixIcon: Icon(Icons.search, color: cs.onSurface.withAlpha(153)),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (_, val, __) => val.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.clear),
                    iconSize: 18,
                    onPressed: () {
                      _controller.clear();
                      widget.onChanged('');
                    },
                  ),
          ),
          border: OutlineInputBorder(
            borderRadius: widget.theme.searchBarBorderRadius ??
                BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          isDense: true,
        ),
      ),
    );
  }
}
