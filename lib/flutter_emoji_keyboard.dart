/// A fully customizable emoji keyboard widget for Flutter.
///
/// ## Quick start
/// ```dart
/// import 'package:flutter_emoji_keyboard/flutter_emoji_keyboard.dart';
///
/// EmojiKeyboard(
///   onEmojiSelected: (emoji) => myController.text += emoji,
/// )
/// ```
///
/// ## Adding language support
/// 1. Declare the asset in your `pubspec.yaml`:
///    ```yaml
///    flutter:
///      assets:
///        - packages/flutter_emoji_keyboard/assets/es.json
///    ```
/// 2. Pass the locale code to the widget:
///    ```dart
///    EmojiKeyboard(locale: 'es', onEmojiSelected: ...)
///    ```
///
/// Supported locale codes: `es`, `fr`, `de`, `pt`, `it`, `nl`,
/// `ru`, `zh`, `ja`, `ko`, `ar`.
library;

export 'src/controller/emoji_keyboard_controller.dart';
export 'src/models/emoji.dart';
export 'src/models/emoji_category.dart';
export 'src/models/skin_tone.dart';
export 'src/widgets/emoji_keyboard.dart';
export 'src/widgets/emoji_keyboard_theme.dart';
