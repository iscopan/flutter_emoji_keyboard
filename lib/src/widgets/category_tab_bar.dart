import 'package:flutter/material.dart';

import '../models/emoji_category.dart';
import 'emoji_keyboard_theme.dart';

/// Horizontal row of category icons.
class CategoryTabBar extends StatelessWidget {
  const CategoryTabBar({
    super.key,
    required this.categories,
    required this.activeIndex,
    required this.onTap,
    required this.theme,
  });

  final List<EmojiCategory> categories;
  final int activeIndex;
  final ValueChanged<int> onTap;
  final EmojiKeyboardTheme theme;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final activeColor = theme.activeTabColor ?? cs.primary;
    final inactiveColor =
        theme.inactiveTabColor ?? cs.onSurface.withAlpha(128);
    final barBg = theme.categoryBarColor ??
        cs.surfaceContainerHighest.withAlpha(180);

    return Container(
      height: 48,
      color: barBg,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final cat = categories[i];
          final isActive = i == activeIndex;
          return InkWell(
            onTap: () => onTap(i),
            child: SizedBox(
              width: 48,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    cat.icon,
                    style: const TextStyle(fontSize: 20),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 2,
                    width: isActive ? 24 : 0,
                    decoration: BoxDecoration(
                      color: isActive ? activeColor : inactiveColor,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
