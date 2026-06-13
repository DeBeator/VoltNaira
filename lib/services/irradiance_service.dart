import 'package:dio/dio.dart';

class IrradianceService {
  final Dio _dio = Dio();

  // Returns expected peak sun hours
  Future<double> fetchExpectedIrradiance(double lat, double lon) async {
    final url = 'https://api.open-meteo.com/v1/forecast'
        '?latitude=$lat&longitude=$lon'
        '&daily=shortwave_radiation_sum'
        '&timezone=Africa%2FLagos'
        '&forecast_days=1';
    
    try {
      final response = await _dio.get(url);
      if (response.statusCode == 200) {
        final daily = response.data['daily'];
        if (daily != null && daily['shortwave_radiation_sum'] != null && daily['shortwave_radiation_sum'].isNotEmpty) {
          double radiationMj = (daily['shortwave_radiation_sum'][0] as num).toDouble();
          // Convert MJ/m² to peak sun hours (kWh/m²)
          return radiationMj / 3.6;
        }
      }
    } catch (_) {
      // Return a standard baseline for Nigeria if API fails
      return 5.5;
    }
    return 5.5; // Default fallback
  }

  // Returns dust factor: 0.0 (clean) to 1.0 (very dusty)
  double calculateDustFactor(double actualWatts, double arrayWattage, double expectedPeakSunHours) {
    if (arrayWattage <= 0 || expectedPeakSunHours <= 0) return 0.0;
    
    // Average daily power output expected
    final expectedWatts = arrayWattage * (expectedPeakSunHours / 24) * 0.8; 
    if (expectedWatts <= 0) return 0.0;
    
    return (1 - (actualWatts / expectedWatts)).clamp(0.0, 1.0);
  }
}
