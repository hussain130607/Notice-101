import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the brief's rules so they can't silently break later:
/// * screens (presentation) and the domain never import the data layer;
/// * user-facing text in widgets goes through easy_localization.
void main() {
  Iterable<File> dartFiles(String dir) => Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (f) =>
            f.path.endsWith('.dart') &&
            !f.path.endsWith('.g.dart') &&
            !f.path.endsWith('.freezed.dart'),
      );

  test('presentation and domain never import the data layer', () {
    final offenders = <String>[];
    for (final layer in ['presentation', 'domain']) {
      for (final file in dartFiles('lib/features/notices/$layer')) {
        for (final line in file.readAsLinesSync()) {
          if (line.startsWith('import') && line.contains('/data/')) {
            offenders.add('${file.path}: $line');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });

  test('every feature follows features/<name>/{data,domain,presentation}', () {
    for (final feature in Directory(
      'lib/features',
    ).listSync().whereType<Directory>()) {
      for (final layer in ['data', 'domain', 'presentation']) {
        expect(
          Directory('${feature.path}/$layer').existsSync(),
          isTrue,
          reason: '${feature.path}/$layer',
        );
      }
    }
  });

  test('no hard-coded user text in widgets', () {
    // A Text/label built straight from a string literal that starts with a
    // letter, e.g. Text('Retry'). Translation keys use 'x'.tr() instead.
    final literalText = RegExp(
      r"""(Text|label:|tooltip:|hintText:)\s*\(?\s*['"][A-Za-z][^'"]*['"]\s*[,)]""",
    );
    final offenders = <String>[];
    for (final file in [
      ...dartFiles('lib/features'),
      ...dartFiles('lib/core/widgets'),
    ]) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (literalText.hasMatch(lines[i]) && !lines[i].contains('.tr(')) {
          offenders.add('${file.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(offenders, isEmpty);
  });

  test('English and Bangla translation files have the same keys', () {
    Set<String> keys(String path) {
      final text = File(path).readAsStringSync();
      return RegExp(
        r'"([A-Za-z]+)"\s*:',
      ).allMatches(text).map((m) => m.group(1)!).toSet();
    }

    expect(
      keys('assets/translations/bn.json'),
      keys('assets/translations/en.json'),
    );
  });
}
