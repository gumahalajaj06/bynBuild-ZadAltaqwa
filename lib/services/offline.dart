import 'api.dart';

/// يحمّل كل المحتوى الثابت مرة واحدة ليعمل التطبيق بدون إنترنت.
class Offline {
  static Future<void> downloadAll(void Function(double, String) onProgress) async {
    onProgress(0, 'الأذكار');
    await Api.adhkar();
    onProgress(.02, 'الأربعون النووية');
    await Api.nawawi();
    onProgress(.04, 'أسماء الله الحسنى');
    await Api.names();
    onProgress(.06, 'الإذاعات');
    await Api.radios();
    onProgress(.08, 'فهرس السور');
    await Api.surahs();
    for (var i = 1; i <= 114; i++) {
      onProgress(.08 + .92 * i / 114, 'سورة رقم $i من 114');
      await Api.ayahs(i);
    }
    onProgress(1, 'اكتمل');
  }
}
