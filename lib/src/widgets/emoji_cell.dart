import 'package:flutter/material.dart';

import '../models/emoji.dart';
import '../widgets/emoji_keyboard_theme.dart';
import 'skin_tone_overlay.dart';

/// A single tappable emoji cell with optional long-press skin-tone picker.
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
    return GestureDetector(
      onTap: () => onTap(resolvedChar),
      onLongPressStart: emoji.hasSkinTone ? _handleLongPress(context) : null,
      child: SizedBox(
        width: theme.emojiCellSize,
        height: theme.emojiCellSize,
        child: Center(
          child: Text(
            resolvedChar,
            style: TextStyle(fontSize: theme.emojiSize),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  GestureLongPressStartCallback _handleLongPress(BuildContext context) {
    return (details) async {
      final box = context.findRenderObject() as RenderBox?;
      if (box == null) return;
      final chosen = await showSkinToneOverlay(
        context: context,
        renderBox: box,
        emoji: emoji,
        emojiSize: theme.emojiSize,
      );
      if (chosen != null) onLongPress?.call(chosen);
    };
  }
}
