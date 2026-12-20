import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Simple file workspace used by the file browser and by tools that
/// exchange data between chat and the local environment.
class FileService {
  Directory? _root;

  Future<Directory> root() async {
    if (_root != null) return _root!;
    final base = await getApplicationDocumentsDirectory();
    _root = Directory('${base.path}/workspace');
    if (!_root!.existsSync()) _root!.createSync(recursive: true);
    return _root!;
  }

  Future<List<FileSystemEntity>> list(String sub) async {
    final dir = Directory('${(await root()).path}/$sub');
    if (!dir.existsSync()) return [];
    return dir.listSync()..sort((a, b) => a.path.compareTo(b.path));
  }

  Future<String> read(String rel) async {
    final f = File('${(await root()).path}/$rel');
    return f.existsSync() ? f.readAsStringSync() : '';
  }

  Future<void> write(String rel, String content) async {
    final f = File('${(await root()).path}/$rel');
    await f.parent.create(recursive: true);
    await f.writeAsString(content);
  }

  Future<void> delete(String rel) async {
    final p = '${(await root()).path}/$rel';
    final e = FileSystemEntity.typeSync(p);
    if (e == FileSystemEntityType.directory) {
      await Directory(p).delete(recursive: true);
    } else if (e != FileSystemEntityType.notFound) {
      await File(p).delete();
    }
  }
}
