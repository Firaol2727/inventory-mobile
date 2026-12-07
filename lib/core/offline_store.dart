import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Saves JSON documents on this phone so Koo works without internet: the last
/// data loaded from the server, and sales recorded while offline.
abstract class OfflineStore {
  Future<Map<String, dynamic>?> read(String name);
  Future<void> write(String name, Map<String, dynamic> data);
  Future<void> delete(String name);
}

/// Files in the app's private support folder (other apps can't read them).
class FileOfflineStore implements OfflineStore {
  FileOfflineStore({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;
  Directory? _folder;

  Future<File> _file(String name) async {
    if (!RegExp(r'^[a-z0-9_\-]+$').hasMatch(name)) {
      throw ArgumentError.value(name, 'name', 'Use a-z, 0-9, "_" and "-"');
    }
    _folder ??= await Directory(
      '${(await _directory()).path}${Platform.pathSeparator}koo_offline',
    ).create(recursive: true);
    return File('${_folder!.path}${Platform.pathSeparator}$name.json');
  }

  @override
  Future<Map<String, dynamic>?> read(String name) async {
    final file = await _file(name);
    if (!await file.exists()) return null;
    try {
      final data = jsonDecode(await file.readAsString());
      return data is Map ? Map<String, dynamic>.from(data) : null;
    } on FormatException {
      return null; // a damaged file is treated as missing
    }
  }

  @override
  Future<void> write(String name, Map<String, dynamic> data) async {
    final file = await _file(name);
    // Write a temporary file first so a crash never leaves half a file.
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(data), flush: true);
    await temp.rename(file.path);
  }

  @override
  Future<void> delete(String name) async {
    final file = await _file(name);
    if (await file.exists()) await file.delete();
  }
}

/// In-memory store for tests.
class MemoryOfflineStore implements OfflineStore {
  final Map<String, String> files = {};

  @override
  Future<Map<String, dynamic>?> read(String name) async {
    final text = files[name];
    return text == null
        ? null
        : Map<String, dynamic>.from(jsonDecode(text) as Map);
  }

  @override
  Future<void> write(String name, Map<String, dynamic> data) async =>
      files[name] = jsonEncode(data);

  @override
  Future<void> delete(String name) async => files.remove(name);
}
