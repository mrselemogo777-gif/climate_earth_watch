import '../../../core/models/district.dart';
import '../../../core/models/prediction.dart';
import '../../../core/network/api_client.dart';

class AnalyticsRepository {
  final ApiClient _client = ApiClient();

  Future<Prediction> getPrediction(String districtId, String districtName) async {
    // Match the dashboard: 2015-11-01 is a real drought dekad
    final response = await _client.classify(
      district: districtName.toUpperCase(),
      year: 2015,
      dekadDate: '2015-11-01',
    );

    final tierStr = response['tier'] as String;
    final tier = switch (tierStr) {
      'HIGH' => RiskTier.high,
      'ELEVATED' => RiskTier.elevated,
      _ => RiskTier.low,
    };

    final featuresList = (response['features'] as List)
        .map((f) => FeatureValue(
              name: f['name'] as String,
              group: f['group'] as String,
              value: (f['value'] as num).toDouble(),
              isPrimary: f['is_primary'] as bool,
            ))
        .toList();

    return Prediction(
      districtId: districtId,
      districtName: districtName,
      year: response['year'] as int,
      dekad: 1,
      tier: tier,
      probability: (response['probability'] as num).toDouble(),
      thresholdUsed: (response['threshold_used'] as num).toDouble(),
      operatingPoint: 'Balanced',
      lagged3moRatio: (response['lagged_3mo_ratio'] as num).toDouble(),
      confirmationLagMax: 0.72,
      ensoOni: featuresList.firstWhere((f) => f.name == 'enso_oni').value,
      features: featuresList,
    );
  }
}
