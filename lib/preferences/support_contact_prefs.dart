/// رقم الخط الساخن وواتساب (ثابت من التطبيق).
class SupportContactPrefs {
  SupportContactPrefs._();

  static const String defaultHotlineDisplay = '0790000000';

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
