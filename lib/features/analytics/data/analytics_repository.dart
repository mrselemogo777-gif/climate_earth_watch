import '../../../core/models/district.dart';
import '../../../core/models/prediction.dart';

class AnalyticsRepository {
  Future<Prediction> getPrediction(String districtId, String districtName) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final features = <FeatureValue>[
      FeatureValue(name: 'r3h_lag1_ratio', group: 'Lagged 3-month ratio', value: 0.68, isPrimary: true),
      FeatureValue(name: 'r3h_lag2_ratio', group: 'Lagged 3-month ratio', value: 0.72, isPrimary: true),
      FeatureValue(name: 'lagged_3mo_ratio', group: 'Cumulative deficit', value: 0.68, isPrimary: true),
      FeatureValue(name: 'enso_oni', group: 'Climate index', value: 1.2, isPrimary: false),
      FeatureValue(name: 'r1h', group: 'Current dekad', value: 3.2, isPrimary: false),
      FeatureValue(name: 'month', group: 'Current dekad', value: 1.0, isPrimary: false),
    ];

    final tier = switch (districtId) {
      'kgalagadi' || 'ghanzi' => RiskTier.high,
      'central' || 'kweneng' || 'southern' => RiskTier.elevated,
      _ => RiskTier.low,
    };

    return Prediction(
      districtId: districtId,
      districtName: districtName,
      year: 2026,
      dekad: 1,
      tier: tier,
      probability: tier == RiskTier.high ? 0.87 : (tier == RiskTier.elevated ? 0.72 : 0.31),
      thresholdUsed: 0.65,
      operatingPoint: 'Balanced',
      lagged3moRatio: 0.68,
      confirmationLagMax: 0.72,
      ensoOni: 1.2,
      features: features,
    );
  }
}
