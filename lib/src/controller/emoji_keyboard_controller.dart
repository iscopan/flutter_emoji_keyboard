import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/emoji_repository.dart';
import '../models/emoji.dart';
import '../models/emoji_category.dart';
import '../models/skin_tone.dart';
import '../utils/emoji_search.dart';
import '../utils/emoji_storage.dart';

/// Controls the state of an [EmojiKeyboard].
///
/// Create a controller to programmatically navigate categories or clear the
/// search. Pass it to [EmojiKeyboard.controller].
class EmojiKeyboardController extends ChangeNotifier {
  EmojiKeyboardController({
    this.locale,
    int initialCategoryIndex = 0,
  }) : _categoryIndex = initialCategoryIndex;

  /// IETF language tag used for localised search (e.g. `'es'`, `'zh'`).
  ///
  /// If the corresponding asset is not declared in the app's `pubspec.yaml`,
  /// the keyboard falls back to English-only search silently.
  final String? locale;

  // ── State ──────────────────────────────────────────────────────────────────

  final EmojiRepository _repo = EmojiRepository.instance;
  final EmojiStorage _storage = EmojiStorage.instance;

  List<String> _recentChars = [];
  Map<String, List<String>> _langKeywords = {};
  SkinTone _skinTone = SkinTone.none;
  String _query = '';
  int _categoryIndex = 0;
  bool _initialized = false;

  // ── Getters ────────────────────────────────────────────────────────────────

  bool get isInitialized => _initialized;
  String get query => _query;
  SkinTone get skinTone => _skinTone;
  int get categoryIndex => _categoryIndex;

  List<EmojiCategory> get categories {
    final base = [EmojiCategory.recent, ..._repo.categories];
    return base;
  }

  EmojiCategory get activeCategory => categories[_categoryIndex];

  /// Emojis to display: search results when searching, category list otherwise.
  List<Emoji> get visibleEmojis {
    if (_query.isNotEmpty) {
      return searchEmojis(
        _repo.all,
        _query,
        langKeywords: _langKeywords.isEmpty ? null : _langKeywords,
      );
    }
    if (activeCategory == EmojiCategory.recent) {
      return _recentChars
          .map((c) => _repo.all.firstWhere(
                (e) => e.char == c || c.startsWith(e.char),
                orElse: () => Emoji(
                  char: c,
                  name: c,
                  keywords: const [],
                  category: EmojiCategory.recent,
                ),
              ))
          .toList(growable: false);
    }
    return _repo.byCategory(activeCategory);
  }

  // ── Initialisation ─────────────────────────────────────────────────────────

  Future<void> init() async {
    if (_initialized) return;
    await Future.wait([
      _loadRecent(),
      _loadSkinTone(),
      _loadLangKeywords(),
    ]);
    _initialized = true;
    notifyListeners();
  }

  Future<void> _loadRecent() async {
    _recentChars = await _storage.loadRecent();
  }

  Future<void> _loadSkinTone() async {
    final idx = await _storage.loadSkinToneIndex();
    _skinTone = SkinTone.values[idx.clamp(0, SkinTone.values.length - 1)];
  }

  Future<void> _loadLangKeywords() async {
    final lang = locale;
    if (lang == null || lang == 'en') return;
    try {
      final assetKey = 'packages/flutter_emoji_keyboard/assets/$lang.json';
      final raw = await rootBundle.loadString(assetKey);
      final decoded = json.decode(raw) as Map<String, dynamic>;
      _langKeywords = decoded.map(
        (k, v) => MapEntry(k, List<String>.from(v as List<dynamic>)),
      );
    } catch (_) {
      // Asset not declared in pubspec.yaml — fall back to English silently.
    }
  }

  // ── User actions ───────────────────────────────────────────────────────────

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  void clearQuery() {
    _query = '';
    notifyListeners();
  }

  void selectCategory(int index) {
    _categoryIndex = index.clamp(0, categories.length - 1);
    _query = '';
    notifyListeners();
  }

  void setSkinTone(SkinTone tone) {
    _skinTone = tone;
    _storage.saveSkinToneIndex(SkinTone.values.indexOf(tone));
    notifyListeners();
  }

  Future<void> recordUsed(String emojiChar) async {
    await _storage.addRecent(emojiChar);
    _recentChars = await _storage.loadRecent();
    notifyListeners();
  }

  Future<void> clearRecent() async {
    await _storage.clearRecent();
    _recentChars = [];
    notifyListeners();
  }

  /// Applies [skinTone] modifier to [emoji] if supported.
  String resolveChar(Emoji emoji) {
    if (!emoji.hasSkinTone || _skinTone == SkinTone.none) return emoji.char;
    return '${emoji.char}${_skinTone.modifier}';
  }
}
