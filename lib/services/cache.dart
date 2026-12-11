import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// تخزين محلي بسيط: كل رابط => ملف JSON في مجلد التطبيق.
class Cache {
  static String _name(String key) {
    var h = 0xcbf29ce484222325 & 0x7fffffffffffffff;
    for (final c in utf8.encode(key)) {
      h = ((h ^ c) * 0x100000001b3) & 0x7fffffffffffffff;
    }
    return '${h.toRadixString(16)}.json';
  }

  static Future<File> _file(String key) async {
    final d = Directory('${(await getApplicationSupportDirectory()).path}/cache');
    if (!await d.exists()) await d.create(recursive: true);
    return File('${d.path}/${_name(key)}');
  }

  static Future<void> put(String key, dynamic json) async =>
      (await _file(key)).writeAsString(jsonEncode(json));

  static Future<dynamic> get(String key) async {
    final f = await _file(key);
    if (!await f.exists()) return null;
    return jsonDecode(await f.readAsString());
  }

  static Future<bool> has(String key) async => (await _file(key)).exists();
}
