import '../../../core/models/district.dart';
import '../../../core/models/prediction.dart';
import '../../../core/network/api_client.dart';

class AnalyticsRepository {
  final ApiClient _client = ApiClient();

  Future<Prediction> getPrediction(String districtId, String districtName) async {
    // Fetch the latest forecast first to get the current live dekad
    final latest = await _client.getLatestClassification();
    final latestDekad = latest.isNotEmpty ? (latest.first['dekad'] as String) : '2026-10-21';

    final response = await _client.classify(
      district: districtName.toUpperCase(),
      dekadDate: latestDekad,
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
      year: int.parse(latestDekad.split("-")[0]),
      dekad: int.parse(latestDekad.split("-")[1]),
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
