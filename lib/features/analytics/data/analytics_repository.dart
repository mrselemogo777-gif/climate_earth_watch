import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/models/district.dart';
import '../../../core/models/prediction.dart';
import '../../../core/network/api_client.dart';

class AnalyticsRepository {
  final ApiClient _client = ApiClient();

  Future<Prediction> getPrediction(String districtId, String districtName) async {
    final box = Hive.box('profile');
    
    // Get the district and dekad the user selected on Live Monitor
    final savedDistrict = box.get('selected_district', defaultValue: districtName.toUpperCase());
    final savedDekad = box.get('selected_dekad', defaultValue: '2026-11-21');

    // Call /predict with the EXACT district and dekad the user selected
    final response = await _client.classify(
      district: savedDistrict,
      dekadDate: savedDekad,
    );

    final tierStr = response['tier'] as String;
    final tier = switch (tierStr) {
      'HIGH' => RiskTier.high,
      'ELEVATED' => RiskTier.elevated,
      _ => RiskTier.low,
    };

    return Prediction(
      districtId: districtId,
      districtName: savedDistrict, // Use the actual selected district
      year: int.parse(savedDekad.split("-")[0]),
      dekad: int.parse(savedDekad.split("-")[1]),
      dekadDate: savedDekad,
      tier: tier,
      probability: (response['probability'] as num).toDouble(),
      thresholdUsed: 0.65,
      operatingPoint: 'Balanced',
      lagged3moRatio: (response['lagged_3mo_ratio'] as num).toDouble(),
      confirmationLagMax: 0.72,
      ensoOni: 0.0,
      features: const [],
    );
  }
}
