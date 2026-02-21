import 'package:flutter/material.dart';

import '../models/emoji.dart';
import '../widgets/emoji_keyboard_theme.dart';
import 'skin_tone_overlay.dart';

/// A single tappable emoji cell with Material ripple and an optional
/// long-press skin-tone picker.
class EmojiCell extends StatelessWidget {
  const EmojiCell({
    super.key,
    required this.emoji,
    required this.resolvedChar,
    required this.onTap,
    required this.theme,
    this.onLongPress,
  });

  final Emoji emoji;

  /// The char to display and emit (may include a skin-tone modifier).
  final String resolvedChar;

  final ValueChanged<String> onTap;

  /// Called when the user long-presses; receives the chosen variant.
  /// If null, long-press has no effect.
  final ValueChanged<String>? onLongPress;

  final EmojiKeyboardTheme theme;

  @override
  Widget build(BuildContext context) {
    final cell = SizedBox(
      width: theme.emojiCellSize,
      height: theme.emojiCellSize,
      child: Center(
        child: Text(
          resolvedChar,
          style: TextStyle(
            fontSize: theme.emojiSize,
            // Let the system render the emoji glyph; no explicit color.
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onTap(resolvedChar),
        onLongPress: emoji.hasSkinTone ? () => _handleLongPress(context) : null,
        borderRadius: BorderRadius.circular(8),
        splashColor: Theme.of(context).colorScheme.primary.withAlpha(40),
        highlightColor: Theme.of(context).colorScheme.primary.withAlpha(20),
        child: cell,
      ),
    );
  }

  Future<void> _handleLongPress(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final chosen = await showSkinToneOverlay(
      context: context,
      renderBox: box,
      emoji: emoji,
      emojiSize: theme.emojiSize,
    );
    if (chosen != null) onLongPress?.call(chosen);
  }
}
