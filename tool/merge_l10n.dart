// Joins l10n/parts/<group>_<locale>.arb into lib/l10n/app_<locale>.arb.
//
//   dart run tool/merge_l10n.dart && flutter gen-l10n
//
// Each screen group keeps its own part files so they are easy to review and
// translate. English is the template: it holds the "@key" descriptions and
// placeholders. Fails when a key is defined twice or a translation is missing
// or has different {placeholders}.
import 'dart:convert';
import 'dart:io';

const locales = ['en', 'am', 'om'];

void main() {
  final parts = Directory('l10n/parts');
  final merged = {
    for (final l in locales) l: <String, dynamic>{'@@locale': l},
  };
  final origin = <String, String>{};
  final problems = <String>[];

  final files =
      parts
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.arb'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final match = RegExp(r'^(.+)_(en|am|om)\.arb$').firstMatch(name);
    if (match == null) {
      problems.add('$name: name must be <group>_<en|am|om>.arb');
      continue;
    }
    final locale = match.group(2)!;
    final Map<String, dynamic> data;
    try {
      data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    } on FormatException catch (e) {
      problems.add('$name: invalid JSON (${e.message})');
      continue;
    }
    data.forEach((key, value) {
      if (key.startsWith('@@')) return;
      final id = '$locale:$key';
      if (origin.containsKey(id)) {
        problems.add('$name: "$key" is already defined in ${origin[id]}');
        return;
      }
      origin[id] = name;
      if (locale != 'en' && key.startsWith('@'))
        return; // metadata lives in English only
      merged[locale]![key] = value;
    });
  }

  final english = merged['en']!;
  final placeholders = RegExp(r'\{(\w+)');
  Set<String> namesIn(String text) =>
      placeholders.allMatches(text).map((m) => m.group(1)!).toSet();
  for (final locale in locales.skip(1)) {
    final target = merged[locale]!;
    for (final key in english.keys.where((k) => !k.startsWith('@'))) {
      final source = english[key];
      final translated = target[key];
      if (translated == null) {
        problems.add('$locale: missing "$key"');
      } else if (source is String && translated is String) {
        // Plural/select messages contain nested braces; only compare the outer names.
        final a = namesIn(source), b = namesIn(translated);
        if (!source.contains(',') && a.difference(b).isNotEmpty) {
          problems.add(
            '$locale: "$key" lacks {${a.difference(b).join('}, {')}}',
          );
        }
      }
    }
    for (final key in target.keys.where(
      (k) => !k.startsWith('@') && !english.containsKey(k),
    )) {
      problems.add('$locale: "$key" has no English source');
    }
  }

  if (problems.isNotEmpty) {
    stderr.writeln(problems.join('\n'));
    exitCode = 1;
    return;
  }
  const encoder = JsonEncoder.withIndent('  ');
  for (final locale in locales) {
    File(
      'lib/l10n/app_$locale.arb',
    ).writeAsStringSync('${encoder.convert(merged[locale])}\n');
  }
  final count = english.keys.where((k) => !k.startsWith('@')).length;
  stdout.writeln(
    'Merged ${files.length} part files: $count strings in ${locales.join(', ')}',
  );
}
