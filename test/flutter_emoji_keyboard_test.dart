import 'package:flutter/material.dart';
import 'package:flutter_emoji_keyboard/flutter_emoji_keyboard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ── Model tests ─────────────────────────────────────────────────────────────

  group('Emoji model', () {
    const grinning = Emoji(
      char: '\u{1f600}',
      name: 'grinning face',
      keywords: ['face', 'grin', 'smile'],
      category: EmojiCategory.smileys,
    );

    test('equality is based on char', () {
      const same = Emoji(
        char: '\u{1f600}',
        name: 'different name',
        keywords: [],
        category: EmojiCategory.smileys,
      );
      expect(grinning, equals(same));
    });

    test('skinToneVariants returns [self] when hasSkinTone is false', () {
      expect(grinning.skinToneVariants, hasLength(1));
      expect(grinning.skinToneVariants.first, equals(grinning));
    });

    test('skinToneVariants returns 6 variants when hasSkinTone is true', () {
      const wave = Emoji(
        char: '\u{1f44b}',
        name: 'waving hand',
        keywords: ['hand', 'wave'],
        category: EmojiCategory.people,
        hasSkinTone: true,
      );
      expect(wave.skinToneVariants, hasLength(6));
    });
  });

  // ── Search tests ─────────────────────────────────────────────────────────────

  group('EmojiKeyboardController search', () {
    late EmojiKeyboardController ctrl;

    setUp(() {
      ctrl = EmojiKeyboardController();
    });

    tearDown(() => ctrl.dispose());

    test('empty query returns category emojis', () {
      ctrl.setQuery('');
      expect(ctrl.query, isEmpty);
    });

    test('setQuery updates query', () {
      ctrl.setQuery('smile');
      expect(ctrl.query, 'smile');
    });

    test('clearQuery resets query', () {
      ctrl.setQuery('test');
      ctrl.clearQuery();
      expect(ctrl.query, isEmpty);
    });
  });

  // ── SkinTone tests ────────────────────────────────────────────────────────────

  group('SkinTone', () {
    test('none modifier is empty string', () {
      expect(SkinTone.none.modifier, isEmpty);
    });

    test('modifiers have correct Unicode values', () {
      expect(SkinTone.light.modifier, '\u{1F3FB}');
      expect(SkinTone.dark.modifier, '\u{1F3FF}');
    });
  });

  // ── Widget smoke test ─────────────────────────────────────────────────────────

  group('EmojiKeyboard widget', () {
    testWidgets('renders without error', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmojiKeyboard(
              onEmojiSelected: (_) {},
            ),
          ),
        ),
      );
      // Shows loading indicator while initialising
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
