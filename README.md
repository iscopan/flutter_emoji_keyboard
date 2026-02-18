# flutter_emoji_keyboard

A fully customizable emoji keyboard widget for Flutter, powered by
**Unicode 17.0** data from the official CLDR and Google Fonts emoji metadata.

Works on **all Flutter platforms**: Android, iOS, macOS, Linux, Windows and Web.

## Features

- 1 761 base emojis (Unicode 17.0), organized in 9 standard categories
- Real-time search in English by default
- Optional multilingual search (12 languages included as opt-in assets)
- Skin-tone variants via long-press picker
- Recently used emojis, persisted with `shared_preferences`
- Fully themeable (`EmojiKeyboardTheme`)
- Programmatic control via `EmojiKeyboardController`
- Data generation tool to update to future Unicode versions with one command

## Getting started

Add the dependency:

```yaml
dependencies:
  flutter_emoji_keyboard: ^1.0.0
```

## Usage

### Basic (English only, zero configuration)

```dart
import 'package:flutter_emoji_keyboard/flutter_emoji_keyboard.dart';

EmojiKeyboard(
  onEmojiSelected: (emoji) {
    myTextController.text += emoji;
  },
)
```

### With another language

1. Declare the language asset in **your app's** `pubspec.yaml`:

```yaml
flutter:
  assets:
    - packages/flutter_emoji_keyboard/assets/es.json
```

1. Pass the locale code to the widget:

```dart
EmojiKeyboard(
  locale: 'es',
  onEmojiSelected: (emoji) { ... },
)
```

Available locale codes: `es` `fr` `de` `pt` `it` `nl` `ru` `zh` `ja` `ko` `ar`

### Custom theme

```dart
EmojiKeyboard(
  onEmojiSelected: (emoji) { ... },
  theme: EmojiKeyboardTheme(
    columnCount: 9,
    emojiSize: 24,
    emojiCellSize: 40,
    backgroundColor: Colors.grey.shade900,
    activeTabColor: Colors.amber,
  ),
)
```

### Programmatic control

```dart
final controller = EmojiKeyboardController(locale: 'es');

// Jump to the Flags category
controller.selectCategory(controller.categories.indexOf(EmojiCategory.flags));

EmojiKeyboard(
  controller: controller,
  onEmojiSelected: (emoji) { ... },
)
```

## Updating to a new Unicode version

1. Download fresh source files:

```sh
./tool/download_sources.sh 17_0
```

1. Regenerate the Dart data:

```sh
dart run tool/generate_emoji_data.dart --version 17_0
```

## Additional information

- File issues at the repository issue tracker.
- PRs welcome, especially for new Unicode versions.
- The generated file `lib/src/data/emoji_data.g.dart` is committed to the
  repository so consumers do not need to run the generator.
