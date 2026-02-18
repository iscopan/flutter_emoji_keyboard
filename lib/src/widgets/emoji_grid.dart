import 'package:flutter/material.dart';

import '../models/emoji.dart';
import '../models/emoji_category.dart';
import 'emoji_cell.dart';
import 'emoji_keyboard_theme.dart';

/// Scrollable grid of emojis with sticky category headers.
///
/// Accepts the full flat list already resolved by the controller
/// (either all-category or search results).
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
      return const Center(child: Text('No results'));
    }

    return CustomScrollView(
      controller: scrollController,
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
        // Bottom padding so last row isn't hidden behind the tab bar
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
      ],
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.category, required this.theme});
  final EmojiCategory category;
  final EmojiKeyboardTheme theme;

  @override
  Widget build(BuildContext context) {
    final style = theme.categoryLabelStyle ??
        Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(160),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            );
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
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
