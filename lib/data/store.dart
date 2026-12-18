import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where the diary lives. One JSON document, on this phone, nowhere else.
abstract class DiaryStore {
  Future<String?> read();
  Future<void> write(String data);
}

class FileDiaryStore implements DiaryStore {
  FileDiaryStore({this.fileName = 'diary.json'});

  final String fileName;
  File? _cached;

  Future<File> _file() async {
    final cached = _cached;
    if (cached != null) return cached;
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}/$fileName');
    _cached = f;
    return f;
  }

  @override
  Future<String?> read() async {
    final f = await _file();
    if (!await f.exists()) return null;
    return f.readAsString();
  }

  @override
  Future<void> write(String data) async {
    final f = await _file();
    await f.parent.create(recursive: true);
    // Write beside the target and rename, so a kill mid-write cannot leave a
    // half-written diary behind.
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(data, flush: true);
    await tmp.rename(f.path);
  }
}

class MemoryDiaryStore implements DiaryStore {
  MemoryDiaryStore([this._data]);
  String? _data;

  @override
  Future<String?> read() async => _data;

  @override
  Future<void> write(String data) async => _data = data;
}
