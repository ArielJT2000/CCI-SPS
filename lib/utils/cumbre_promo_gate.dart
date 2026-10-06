import 'package:shared_preferences/shared_preferences.dart';

/// El promo de la Cumbre se muestra una vez por semana.
/// El ciclo empieza el viernes. Si abren la Cumbre ese día, se reproduce entonces.
/// Si no entran el viernes, se muestra la próxima vez que abran la Cumbre,
/// y no vuelve a salir hasta el viernes siguiente.
class CumbrePromoGate {
  static const _key = 'cumbre_promo_cycle_friday';

  static DateTime cycleFriday(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final daysSinceFriday = (today.weekday - DateTime.friday + 7) % 7;
    return today.subtract(Duration(days: daysSinceFriday));
  }

  static String _stamp(DateTime friday) {
    final month = friday.month.toString().padLeft(2, '0');
    final day = friday.day.toString().padLeft(2, '0');
    return '${friday.year}-$month-$day';
  }

  static Future<bool> shouldShow() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_key) != _stamp(cycleFriday(DateTime.now()));
    } catch (_) {
      return false;
    }
  }

  static Future<void> markShown() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, _stamp(cycleFriday(DateTime.now())));
    } catch (_) {}
  }
}
