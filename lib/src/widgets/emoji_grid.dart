import 'package:flutter/material.dart';

import '../models/emoji.dart';
import '../models/emoji_category.dart';
import 'emoji_cell.dart';
import 'emoji_keyboard_theme.dart';

/// Scrollable grid of emojis with sticky-style category headers.
///
/// Matches the Gboard native layout: a compact uppercase label above each
/// category section, followed by an 8-column grid of tappable emoji cells.
class EmojiGrid extends StatelessWidget {
  const EmojiGrid({
    super.key,
    required this.sections,
    required this.onEmojiTap,
    required this.onEmojiLongPress,
    required this.resolveChar,
    required this.theme,
    this.scrollController,
  });

  /// Map of category → emojis to display (preserves insertion order).
  final Map<EmojiCategory, List<Emoji>> sections;

  final ValueChanged<String> onEmojiTap;
  final ValueChanged<String> onEmojiLongPress;

  /// Resolves the final character for an emoji (applies skin tone).
  final String Function(Emoji) resolveChar;

  final EmojiKeyboardTheme theme;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty || sections.values.every((l) => l.isEmpty)) {
      return Center(
        child: Text(
          'No results',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withAlpha(120),
              ),
        ),
      );
    }

    return CustomScrollView(
      controller: scrollController,
      // Slight horizontal padding matching Gboard's grid inset.
      physics: const BouncingScrollPhysics(),
      slivers: [
        for (final entry in sections.entries)
          if (entry.value.isNotEmpty) ...[
            _CategoryHeader(category: entry.key, theme: theme),
            _EmojiSliverGrid(
              emojis: entry.value,
              onTap: onEmojiTap,
              onLongPress: onEmojiLongPress,
              resolveChar: resolveChar,
              theme: theme,
            ),
          ],
        // Breathing room at the bottom so the last row is not clipped.
        const SliverToBoxAdapter(child: SizedBox(height: 6)),
      ],
    );
  }
}

/// Compact uppercase label above each emoji section, styled like Gboard's
/// thin grey category titles.
class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.category, required this.theme});
  final EmojiCategory category;
  final EmojiKeyboardTheme theme;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor =
        isDark ? const Color(0xFF9AA0A6) : const Color(0xFF5F6368);

    final style = theme.categoryLabelStyle ??
        TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: defaultColor,
        );

    return SliverToBoxAdapter(
      child: Padding(
        // Gboard uses ~8dp top, 12dp horizontal, 2dp bottom.
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 2),
        child: Text(category.label.toUpperCase(), style: style),
      ),
    );
  }
}

class _EmojiSliverGrid extends StatelessWidget {
  const _EmojiSliverGrid({
    required this.emojis,
    required this.onTap,
    required this.onLongPress,
    required this.resolveChar,
    required this.theme,
  });

  final List<Emoji> emojis;
  final ValueChanged<String> onTap;
  final ValueChanged<String> onLongPress;
  final String Function(Emoji) resolveChar;
  final EmojiKeyboardTheme theme;

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: theme.columnCount,
        mainAxisExtent: theme.emojiCellSize,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          final emoji = emojis[i];
          return EmojiCell(
            emoji: emoji,
            resolvedChar: resolveChar(emoji),
            onTap: onTap,
            onLongPress: onLongPress,
            theme: theme,
          );
        },
        childCount: emojis.length,
      ),
    );
  }
}
