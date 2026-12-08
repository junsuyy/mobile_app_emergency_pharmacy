/// Encapsulation: centralizes business rule constants (stock, radius, freshness, Bali bounds).
class AppRules {
  const AppRules._();

  static const int maxLimitedStock = 5;
  static const List<int> radiusStepsKm = <int>[5, 10, 20, 50];
  static const Duration staleThreshold = Duration(hours: 24);

  static const double baliMinLat = -8.90;
  static const double baliMaxLat = -8.00;
  static const double baliMinLng = 114.40;
  static const double baliMaxLng = 115.75;

  static bool isWithinBali(double lat, double lng) {
    return lat >= baliMinLat &&
        lat <= baliMaxLat &&
        lng >= baliMinLng &&
        lng <= baliMaxLng;
  }
}
