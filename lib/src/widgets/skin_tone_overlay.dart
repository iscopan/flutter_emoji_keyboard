import 'package:flutter/material.dart';

import '../models/emoji.dart';

/// Long-press overlay that shows the 6 skin-tone variants of an emoji.
class SkinToneOverlay extends StatelessWidget {
  const SkinToneOverlay({
    super.key,
    required this.emoji,
    required this.onSelected,
    this.emojiSize = 28,
  });

  final Emoji emoji;
  final ValueChanged<String> onSelected;
  final double emojiSize;

  @override
  Widget build(BuildContext context) {
    final variants = emoji.skinToneVariants;
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: variants
            .map((v) => InkWell(
                  onTap: () => onSelected(v.char),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      v.char,
                      style: TextStyle(fontSize: emojiSize),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

/// Shows a [SkinToneOverlay] as a floating popup anchored to [renderBox].
Future<String?> showSkinToneOverlay({
  required BuildContext context,
  required RenderBox renderBox,
  required Emoji emoji,
  double emojiSize = 28,
}) async {
  final overlay = Overlay.of(context);
  final pos = renderBox.localToGlobal(Offset.zero);

  late OverlayEntry entry;
  String? result;

  entry = OverlayEntry(builder: (ctx) {
    return Stack(
      children: [
        // Dismiss on tap outside
        Positioned.fill(
          child: GestureDetector(
            onTap: () => entry.remove(),
            behavior: HitTestBehavior.opaque,
            child: const SizedBox.expand(),
          ),
        ),
        Positioned(
          left: pos.dx - 4,
          top: pos.dy - emojiSize * 2.4,
          child: SkinToneOverlay(
            emoji: emoji,
            emojiSize: emojiSize,
            onSelected: (char) {
              result = char;
              entry.remove();
            },
          ),
        ),
      ],
    );
  });

  overlay.insert(entry);
  // Wait until the entry is removed
  await Future<void>.delayed(const Duration(milliseconds: 50));
  while (entry.mounted) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  return result;
}
