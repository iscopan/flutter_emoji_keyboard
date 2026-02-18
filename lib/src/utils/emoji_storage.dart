import 'package:shared_preferences/shared_preferences.dart';

const _kRecentKey = 'flutter_emoji_keyboard_recent';
const _kSkinToneKey = 'flutter_emoji_keyboard_skin_tone';
const _kMaxRecent = 48;

/// Persists recently used emojis and the preferred skin-tone index.
class EmojiStorage {
  EmojiStorage._();
  static final EmojiStorage instance = EmojiStorage._();

  // ── Recent emojis ──────────────────────────────────────────────────────────

  Future<List<String>> loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kRecentKey) ?? [];
  }

  Future<void> addRecent(String emojiChar) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kRecentKey) ?? [];
    list
      ..remove(emojiChar)
      ..insert(0, emojiChar);
    if (list.length > _kMaxRecent) list.length = _kMaxRecent;
    await prefs.setStringList(_kRecentKey, list);
  }

  Future<void> clearRecent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kRecentKey);
  }

  // ── Skin tone ──────────────────────────────────────────────────────────────

  Future<int> loadSkinToneIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kSkinToneKey) ?? 0;
  }

  Future<void> saveSkinToneIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kSkinToneKey, index);
  }
}
