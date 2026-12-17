// Copies the Terms of Use and Privacy Policy from ../legal into assets/legal,
// where the app reads them (More → Terms and privacy).
//
//   dart run tool/sync_legal.dart
//
// Edit the files in ../legal, not the copies. Each document must exist in
// every app language: <name>.<en|am|om>.md.
import 'dart:io';

const documents = ['terms-of-use', 'privacy-policy'];
const locales = ['en', 'am', 'om'];

void main() {
  final source = Directory('../legal');
  final target = Directory('assets/legal')..createSync(recursive: true);
  final missing = <String>[];
  for (final document in documents) {
    for (final locale in locales) {
      final name = '$document.$locale.md';
      final file = File('${source.path}/$name');
      if (!file.existsSync()) {
        missing.add(name);
        continue;
      }
      file.copySync('${target.path}/$name');
    }
  }
  if (missing.isNotEmpty) {
    stderr.writeln('Missing in ../legal: ${missing.join(', ')}');
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'Copied ${documents.length * locales.length} files to assets/legal',
  );
}
