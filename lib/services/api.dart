import 'dart:convert';
import 'package:http/http.dart' as http;
import 'cache.dart';

class Api {
  /// شبكة أولاً، وعند الفشل (لا إنترنت) نقرأ آخر نسخة محفوظة.
  static Future<dynamic> _get(String url) async {
    try {
      final r = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 30));
      if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
      final j = jsonDecode(utf8.decode(r.bodyBytes));
      await Cache.put(url, j);
      return j;
    } catch (e) {
      final c = await Cache.get(url);
      if (c != null) return c;
      throw Exception('لا يوجد اتصال بالإنترنت ولا نسخة محفوظة بعد');
    }
  }

  static double _r(double v) => (v * 100).roundToDouble() / 100;

  // مواقيت الصلاة + التاريخ الهجري (Aladhan)
  static Future<Map<String, dynamic>> prayer(double lat, double lon) async =>
      Map<String, dynamic>.from((await _get(
          'https://api.aladhan.com/v1/timings?latitude=${_r(lat)}&longitude=${_r(lon)}&method=4'))['data']);

  // القرآن الكريم (AlQuran Cloud)
  static Future<List> surahs() async => (await _get('https://api.alquran.cloud/v1/surah'))['data'];
  static Future<List> ayahs(int n) async =>
      (await _get('https://api.alquran.cloud/v1/surah/$n/quran-uthmani'))['data']['ayahs'];
  static String surahAudio(int n) => 'https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/$n.mp3';

  // الأذكار
  static Future<Map<String, dynamic>> adhkar() async => Map<String, dynamic>.from(await _get(
      'https://raw.githubusercontent.com/nawafalqari/azkar-api/56df51279ab6eb86dc2f6202c7de26c8948331c1/azkar.json'));

  // الأربعون النووية
  static Future<List> nawawi() async => (await _get(
      'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-nawawi.json'))['hadiths'];

  // إذاعات القرآن (MP3Quran)
  static Future<List> radios() async =>
      (await _get('https://mp3quran.net/api/v3/radios?language=ar'))['radios'];

  // أسماء الله الحسنى
  static Future<List> names() async => (await _get('https://api.aladhan.com/v1/asmaAlHusna'))['data'];

  // أقرب المساجد (OpenStreetMap / Overpass) مع حفظ آخر نتيجة لنفس المنطقة
  static Future<List> mosques(double lat, double lon) async {
    final key = 'mosques:${_r(lat)}:${_r(lon)}';
    try {
      final q =
          '[out:json][timeout:25];node["amenity"="place_of_worship"]["religion"="muslim"](around:3000,$lat,$lon);out 60;';
      final r = await http
          .post(Uri.parse('https://overpass-api.de/api/interpreter'), body: {'data': q})
          .timeout(const Duration(seconds: 40));
      final j = jsonDecode(utf8.decode(r.bodyBytes))['elements'] as List;
      await Cache.put(key, j);
      return j;
    } catch (_) {
      final c = await Cache.get(key);
      if (c != null) return c as List;
      throw Exception('تعذّر جلب المساجد، تحقق من الاتصال');
    }
  }
}
