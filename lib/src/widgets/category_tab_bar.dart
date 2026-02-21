import 'package:flutter/material.dart';

import '../models/emoji_category.dart';
import 'emoji_keyboard_theme.dart';

/// Bottom strip of category icons that matches the native Gboard layout.
///
/// Features:
/// - Animated sliding indicator pill that travels between tabs.
/// - Optional backspace button pinned to the trailing edge.
/// - Scrollable when there are more categories than fit the screen.
class CategoryTabBar extends StatefulWidget {
  const CategoryTabBar({
    super.key,
    required this.categories,
    required this.activeIndex,
    required this.onTap,
    required this.theme,
    this.onBackspace,
  });

  final List<EmojiCategory> categories;
  final int activeIndex;
  final ValueChanged<int> onTap;
  final EmojiKeyboardTheme theme;

  /// Called when the user taps the backspace button.
  /// If null, the button is hidden regardless of
  /// [EmojiKeyboardTheme.showDeleteButton].
  final VoidCallback? onBackspace;

  @override
  State<CategoryTabBar> createState() => _CategoryTabBarState();
}

class _CategoryTabBarState extends State<CategoryTabBar>
    with SingleTickerProviderStateMixin {
  static const double _tabWidth = 48.0;
  static const double _deleteWidth = 48.0;
  static const double _indicatorHeight = 3.0;
  static const double _indicatorWidth = 24.0;

  late AnimationController _animCtrl;
  late Animation<double> _indicatorAnim;

  @override
  void initState() {
    super.initState();
    final initial = widget.activeIndex.toDouble();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _indicatorAnim = Tween<double>(begin: initial, end: initial).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didUpdateWidget(CategoryTabBar old) {
    super.didUpdateWidget(old);
    if (old.activeIndex != widget.activeIndex) {
      final from = _indicatorAnim.value;
      final to = widget.activeIndex.toDouble();
      _indicatorAnim = Tween<double>(begin: from, end: to).animate(
        CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
      );
      _animCtrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activeColor = widget.theme.activeTabColor ??
        (isDark ? const Color(0xFF8AB4F8) : const Color(0xFF1A73E8));
    final inactiveColor = widget.theme.inactiveTabColor ??
        (isDark ? const Color(0xFF9AA0A6) : const Color(0xFF5F6368));
    final indicatorColor = widget.theme.indicatorColor ?? activeColor;
    final barBg = widget.theme.categoryBarColor ??
        (isDark ? const Color(0xFF1A1A1A) : const Color(0xFFEAEAEA));

    final showDelete =
        widget.theme.showDeleteButton && widget.onBackspace != null;

    return Container(
      height: widget.theme.tabBarHeight,
      color: barBg,
      child: Row(
        children: [
          // ── Scrollable category icons + sliding indicator ──────────────
          Expanded(
            child: Stack(
              children: [
                // Icon list
                ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.categories.length,
                  itemExtent: _tabWidth,
                  padding: EdgeInsets.zero,
                  itemBuilder: (context, i) {
                    final cat = widget.categories[i];
                    return _TabItem(
                      icon: cat.icon,
                      isActive: i == widget.activeIndex,
                      onTap: () => widget.onTap(i),
                    );
                  },
                ),

                // Animated sliding indicator bar (bottom edge)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: _indicatorHeight,
                  child: AnimatedBuilder(
                    animation: _indicatorAnim,
                    builder: (_, __) {
                      final left = _indicatorAnim.value * _tabWidth +
                          (_tabWidth - _indicatorWidth) / 2;
                      return Stack(
                        children: [
                          Positioned(
                            left: left,
                            top: 0,
                            bottom: 0,
                            width: _indicatorWidth,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: indicatorColor,
                                borderRadius: BorderRadius.circular(
                                    _indicatorHeight / 2),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // ── Vertical separator ─────────────────────────────────────────
          if (showDelete)
            Container(
              width: 1,
              height: 28,
              color: cs.outlineVariant.withAlpha(120),
            ),

          // ── Backspace / delete button ──────────────────────────────────
          if (showDelete)
            SizedBox(
              width: _deleteWidth,
              height: widget.theme.tabBarHeight,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onBackspace,
                  borderRadius: BorderRadius.circular(8),
                  child: Center(
                    child: Icon(
                      Icons.backspace_outlined,
                      size: 20,
                      color: inactiveColor,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A single icon tab cell with an animated scale on activation.
class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 48,
        child: Center(
          child: AnimatedScale(
            scale: isActive ? 1.15 : 1.0,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            child: Text(
              icon,
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
      ),
    );
  }
}
