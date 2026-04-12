import 'package:shared_preferences/shared_preferences.dart';

/// رقم الخط الساخن وواتساب (يُشتق من نفس الرقم) قابل للتعديل من التطبيق.
class SupportContactPrefs {
  SupportContactPrefs._();

  static const String _keyHotline = 'support.hotline_display';
  static const String defaultHotlineDisplay = '0790000000';

  static Future<String> getHotlineDisplay() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_keyHotline) ?? defaultHotlineDisplay;
  }

  static Future<void> setHotlineDisplay(String raw) async {
    final normalized = normalizeForStorage(raw);
    final p = await SharedPreferences.getInstance();
    await p.setString(_keyHotline, normalized);
  }

  /// يبقي الأرقام فقط؛ إن فارغ يعيد الافتراضي.
  static String normalizeForStorage(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return defaultHotlineDisplay;
    if (digits.startsWith('962') && digits.length >= 12) {
      return '0${digits.substring(3)}';
    }
    if (digits.length == 9 && digits.startsWith('7')) {
      return '0$digits';
    }
    if (digits.startsWith('0') && digits.length >= 9) {
      return digits;
    }
    return digits.startsWith('0') ? digits : '0$digits';
  }

  /// عرض للواجهة (نفس المخزن بعد التطبيع).
  static String displayFromStored(String stored) =>
      stored.isEmpty ? defaultHotlineDisplay : stored;

  static Uri telUri(String displayOrStored) {
    final d = displayOrStored.replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) {
      return telUri(defaultHotlineDisplay);
    }
    String national = d;
    if (national.startsWith('962')) {
      return Uri.parse('tel:+$national');
    }
    if (national.startsWith('0')) {
      return Uri.parse('tel:+962${national.substring(1)}');
    }
    if (national.startsWith('7') && national.length == 9) {
      return Uri.parse('tel:+962$national');
    }
    return Uri.parse('tel:+962$national');
  }

  static Uri whatsappUri(String displayOrStored) {
    final d = displayOrStored.replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) {
      return whatsappUri(defaultHotlineDisplay);
    }
    String wa = d;
    if (wa.startsWith('0')) {
      wa = '962${wa.substring(1)}';
    } else if (!wa.startsWith('962')) {
      if (wa.startsWith('7') && wa.length == 9) {
        wa = '962$wa';
      } else {
        wa = '962$wa';
      }
    }
    return Uri.parse('https://wa.me/$wa');
  }
}
