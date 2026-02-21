import 'package:flutter/material.dart';
import 'package:flutter_emoji_keyboard/flutter_emoji_keyboard.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emoji Keyboard Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const _HomePage(),
    );
  }
}

class _HomePage extends StatefulWidget {
  const _HomePage();

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  final TextEditingController _textCtrl = TextEditingController();
  bool _showKeyboard = false;
  String _locale = 'en';

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  void _onEmojiSelected(String emoji) {
    final sel = _textCtrl.selection;
    final text = _textCtrl.text;
    final newText = sel.isValid
        ? text.replaceRange(sel.start, sel.end, emoji)
        : text + emoji;
    _textCtrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: (sel.isValid ? sel.start : text.length) + emoji.length,
      ),
    );
  }

  void _onBackspace() {
    final sel = _textCtrl.selection;
    final text = _textCtrl.text;
    if (text.isEmpty) return;
    final offset = sel.isValid ? sel.baseOffset : text.length;
    if (offset == 0) return;
    // Delete one Unicode character (handles multi-code-unit emojis naively).
    final newText = text.substring(0, offset - 1) + text.substring(offset);
    _textCtrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: offset - 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emoji Keyboard Demo'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Change language',
            icon: const Icon(Icons.language),
            onSelected: (val) => setState(() => _locale = val),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en', child: Text('English (default)')),
              PopupMenuItem(value: 'es', child: Text('Spanish')),
              PopupMenuItem(value: 'ja', child: Text('Japanese')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _textCtrl,
              onTap: () => setState(() => _showKeyboard = true),
              decoration: InputDecoration(
                hintText: 'Tap to type with emojis...',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_showKeyboard
                      ? Icons.keyboard_hide
                      : Icons.emoji_emotions_outlined),
                  onPressed: () =>
                      setState(() => _showKeyboard = !_showKeyboard),
                ),
              ),
            ),
          ),
          if (_showKeyboard)
            EmojiKeyboard(
              locale: _locale == 'en' ? null : _locale,
              onEmojiSelected: _onEmojiSelected,
              onBackspace: _onBackspace,
              theme: const EmojiKeyboardTheme(
                columnCount: 8,
                emojiSize: 26,
                emojiCellSize: 42,
              ),
            ),
          if (!_showKeyboard)
            const Expanded(
              child: Center(
                child: Text(
                  'Tap the text field to open the keyboard.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
