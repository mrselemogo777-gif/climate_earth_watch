import '../../../core/models/district.dart';
import '../../../core/models/prediction.dart';
import '../../../core/network/api_client.dart';

class AnalyticsRepository {
  final ApiClient _client = ApiClient();

  Future<Prediction> getPrediction(String districtId, String districtName) async {
    final response = await _client.classify(
      district: districtName.toUpperCase(),
      dekadDate: '2026-10-21',
    );

    final tierStr = response['tier'] as String;
    final tier = switch (tierStr) {
      'HIGH' => RiskTier.high,
      'ELEVATED' => RiskTier.elevated,
      _ => RiskTier.low,
    };

    return Prediction(
      districtId: districtId,
      districtName: districtName,
      year: 2026,
      dekad: 30,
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
