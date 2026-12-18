/// One clock for the whole app.
///
/// Screens and the report read the time through here, so a test can freeze it
/// and a store frame is the same image every run. Nothing else may call
/// DateTime.now() directly.
class AppClock {
  AppClock._();

  static DateTime Function() _now = DateTime.now;

  static DateTime now() => _now();

  static void freeze(DateTime value) => _now = () => value;

  static void reset() => _now = DateTime.now;
}
