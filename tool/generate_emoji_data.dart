// ignore_for_file: avoid_print
/// Emoji data generator.
///
/// Fetches the latest emoji ordering from googlefonts/emoji-metadata and
/// multilingual annotations from unicode-org/cldr-json, then generates
/// `lib/src/data/emoji_data.g.dart`.
///
/// Run from the package root:
///   dart run tool/generate_emoji_data.dart
///
/// Optional flags:
///   --langs en,es,fr,de,pt    Comma-separated CLDR locale codes to include.
///                             Defaults to: en,es,fr,de,pt,it,nl,ru,zh,ja,ko,ar
///   --version 16_0            Emoji metadata version tag (default: 17_0).
library;

import 'dart:convert';
import 'dart:io';

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

const _defaultLangs = [
  'en',
  'es',
  'fr',
  'de',
  'pt',
  'it',
  'nl',
  'ru',
  'zh',
  'ja',
  'ko',
  'ar',
];

const _outputPath = 'lib/src/data/emoji_data.g.dart';

// ---------------------------------------------------------------------------
// Category mapping: emoji-metadata group name → Dart EmojiCategory value
// ---------------------------------------------------------------------------

const _groupToCategory = <String, String>{
  // googlefonts/emoji-metadata 15.x names
  'Smileys and emotions': 'smileys',
  'People': 'people',
  'Animals and nature': 'animals',
  'Food and drink': 'food',
  'Travel and places': 'travel',
  'Activities and events': 'activities',
  'Objects': 'objects',
  'Symbols': 'symbols',
  'Flags': 'flags',
  // Unicode CLDR / other ordering names (kept for forward-compat)
  'Smileys & Emotion': 'smileys',
  'People & Body': 'people',
  'Component': '_skip',
  'Animals & Nature': 'animals',
  'Food & Drink': 'food',
  'Travel & Places': 'travel',
  'Activities': 'activities',
};

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Reads a local file under [dataDir] and returns its content.
String _readLocal(String dataDir, String filename) {
  final file = File('$dataDir/$filename');
  if (!file.existsSync()) {
    throw FileSystemException(
      'Source file not found. Run `./tool/download_sources.sh` first.',
      file.path,
    );
  }
  return file.readAsStringSync();
}

String _codePointsToString(List<dynamic> codePoints) =>
    String.fromCharCodes(codePoints.cast<int>());

bool _hasSkinToneSupport(Map<String, dynamic> emojiEntry) {
  final alternates = (emojiEntry['alternates'] as List<dynamic>?) ?? [];
  for (final alt in alternates) {
    if (alt is List) {
      for (final cp in alt) {
        if (cp is int && cp >= 0x1F3FB && cp <= 0x1F3FF) return true;
      }
    }
  }
  return false;
}

/// Converts [s] to a Dart string literal body (no surrounding quotes) where
/// every non-ASCII codepoint is replaced with a `\u{XXXX}` escape sequence.
/// This keeps generated files as pure ASCII, which avoids content-filtering
/// issues when the source is processed by tools.
String _escapeDartString(String s) {
  final buf = StringBuffer();
  for (final rune in s.runes) {
    if (rune == 0x5C) {
      buf.write(r'\\'); // backslash
    } else if (rune == 0x24) {
      buf.write(r'\$'); // dollar sign (Dart interpolation)
    } else if (rune == 0x27) {
      buf.write(r"\'"); // single quote
    } else if (rune < 0x20) {
      buf.write('\\u{${rune.toRadixString(16)}}'); // control chars
    } else if (rune > 0x7E) {
      buf.write('\\u{${rune.toRadixString(16)}}'); // non-ASCII → escape
    } else {
      buf.writeCharCode(rune);
    }
  }
  return buf.toString();
}

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------

Future<void> main(List<String> args) async {
  // --- Parse arguments ---
  var langs = List<String>.from(_defaultLangs);
  var emojiVersion = '17_0';

  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--langs' && i + 1 < args.length) {
      langs = args[i + 1].split(',').map((l) => l.trim()).toList();
    }
    if (args[i] == '--version' && i + 1 < args.length) {
      emojiVersion = args[i + 1].trim();
    }
  }

  const dataDir = 'tool/data';

  print('▶ Generating emoji data (Unicode $emojiVersion)');
  print('  Languages: ${langs.join(', ')}');
  print('  Reading local files from $dataDir/');
  print('  (Run ./tool/download_sources.sh to refresh source files)\n');

  // --- Read emoji ordering from local file ---
  final metadataJson = json.decode(
    _readLocal(dataDir, 'emoji_${emojiVersion}_ordering.json'),
  ) as List<dynamic>;

  // --- Read CLDR annotations from local files ---
  // Structure: { "annotations": { "annotations": { "<emoji>": { "default": [...], "tts": [...] } } } }
  final cldrByLang = <String, Map<String, dynamic>>{};
  for (final lang in langs) {
    final filename = 'cldr_annotations_$lang.json';
    try {
      final decoded = json.decode(
        _readLocal(dataDir, filename),
      ) as Map<String, dynamic>;
      final inner = (decoded['annotations']
          as Map<String, dynamic>)['annotations'] as Map<String, dynamic>;
      cldrByLang[lang] = inner;
      print('  ✓ $lang (${inner.length} annotations)');
    } catch (e) {
      print('  ⚠ Skipping "$lang": $e');
    }
  }

  // --- Build emoji list ---
  final buffer = StringBuffer();
  final emojiLines = <String>[];
  // langData[languageCode][emojiChar] = [keyword, ...]
  final langData = <String, Map<String, List<String>>>{};
  var totalCount = 0;
  var skippedCount = 0;
  final skippedGroups = <String>[];

  for (final group in metadataJson) {
    final groupName = group['group'] as String;
    final category = _groupToCategory[groupName];
    if (category == null || category == '_skip') {
      skippedCount++;
      skippedGroups.add(groupName);
      continue;
    }

    final emojis = (group['emoji'] as List<dynamic>);
    for (final emojiEntry in emojis) {
      final entry = emojiEntry as Map<String, dynamic>;
      final base = (entry['base'] as List<dynamic>);
      final char = _codePointsToString(base);
      final hasSkinTone = _hasSkinToneSupport(entry);

      // --- Resolve CLDR annotation lookup keys ---
      // CLDR may index emojis with or without the U+FE0F variation selector.
      // We try multiple keys so we find annotations even when the metadata
      // codepoint list differs from the CLDR key.
      const vs16 = '\uFE0F';
      final lookupKeys = <String>{
        char,
        char.replaceAll(vs16, ''), // without variation selector
        '$char$vs16', // with variation selector appended
      };

      Map<String, dynamic>? cldrLookup(Map<String, dynamic> map) {
        for (final k in lookupKeys) {
          final v = map[k];
          if (v != null) return v as Map<String, dynamic>;
        }
        return null;
      }

      // --- Derive ISO code for regional-indicator flag sequences ---
      // e.g. codepoints [0x1F1FA, 0x1F1F8] -> "US"
      String? isoCode;
      if (base.length == 2) {
        final a = base[0] as int;
        final b = base[1] as int;
        if (a >= 0x1F1E6 && a <= 0x1F1FF && b >= 0x1F1E6 && b <= 0x1F1FF) {
          isoCode = String.fromCharCodes([a - 0x1F1E6 + 65, b - 0x1F1E6 + 65]);
        }
      }

      // --- Get English name and keywords (Dart-embedded, English only) ---
      final enAnnotations = cldrLookup(cldrByLang['en'] ?? {});
      final name =
          ((enAnnotations?['tts'] as List<dynamic>?)?.first as String?) ??
              (isoCode != null ? 'flag $isoCode' : '');
      final enKeywords = <String>{};
      if (enAnnotations != null) {
        enKeywords.addAll(((enAnnotations['default'] as List<dynamic>?) ?? [])
            .cast<String>());
        final tts = (enAnnotations['tts'] as List<dynamic>?)?.cast<String>();
        if (tts != null) enKeywords.addAll(tts);
      }
      if (isoCode != null) enKeywords.addAll(['flag', isoCode]);
      final emoticons =
          ((entry['emoticons'] as List<dynamic>?) ?? []).cast<String>();
      enKeywords.addAll(emoticons);

      // --- Collect per-language keywords for JSON asset files ---
      for (final lang in langs) {
        if (lang == 'en') continue;
        final ann = cldrLookup(cldrByLang[lang] ?? {});
        if (ann == null) continue;
        final kws = <String>{};
        kws.addAll(((ann['default'] as List<dynamic>?) ?? []).cast<String>());
        final tts = (ann['tts'] as List<dynamic>?)?.cast<String>();
        if (tts != null) kws.addAll(tts);
        if (kws.isNotEmpty) {
          langData.putIfAbsent(lang, () => {})[char] = kws.toList();
        }
      }

      // --- Emit Dart entry (English only, all non-ASCII escaped) ---
      final charEscaped = _escapeDartString(char);
      final nameEscaped = _escapeDartString(name);
      final keywordsList =
          enKeywords.map((k) => "'${_escapeDartString(k)}'").join(', ');

      emojiLines.add(
        "  Emoji(char: '$charEscaped', name: '$nameEscaped', "
        "keywords: [$keywordsList], "
        'category: EmojiCategory.$category'
        '${hasSkinTone ? ', hasSkinTone: true' : ''})',
      );
      totalCount++;
    }
  }

  // --- Write Dart file ---
  buffer.writeln('// GENERATED CODE – DO NOT MODIFY BY HAND.');
  buffer.writeln(
      '// Run `dart run tool/generate_emoji_data.dart` to regenerate.');
  buffer.writeln('//');
  buffer.writeln('// Unicode Emoji version: $emojiVersion');
  buffer.writeln('// Generated on: ${DateTime.now().toIso8601String()}');
  buffer.writeln('// Total emojis: $totalCount');
  buffer.writeln();
  buffer.writeln(
      "// ignore_for_file: lines_longer_than_80_chars, prefer_single_quotes");
  buffer.writeln();
  buffer.writeln("import '../models/emoji.dart';");
  buffer.writeln("import '../models/emoji_category.dart';");
  buffer.writeln();
  buffer.writeln('/// All built-in emojis ordered as in the Unicode standard.');
  buffer.writeln('const List<Emoji> kAllEmojis = [');
  buffer.writeln(emojiLines.join(',\n'));
  buffer.writeln('];');

  final outputFile = File(_outputPath);
  await outputFile.create(recursive: true);
  await outputFile.writeAsString(buffer.toString());

  // --- Write per-language JSON asset files ---
  final assetsDir = Directory('assets');
  await assetsDir.create(recursive: true);
  var jsonCount = 0;
  for (final entry in langData.entries) {
    final lang = entry.key;
    final data = entry.value;
    final jsonFile = File('assets/$lang.json');
    await jsonFile.writeAsString(json.encode(data));
    jsonCount++;
  }

  print('');
  print('Generated $_outputPath ($totalCount emojis)');
  print('Generated $jsonCount language JSON files in assets/');
  if (skippedCount > 0) {
    print('Skipped $skippedCount group(s): ${skippedGroups.join(', ')}');
  }
}
