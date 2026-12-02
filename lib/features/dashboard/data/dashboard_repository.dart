import '../../../core/models/district.dart';
import '../../../core/network/api_client.dart';

class DashboardRepository {
  final ApiClient _client = ApiClient();

  Future<List<District>> getDistricts() async {
    final data = await _client.getLatestClassification();
    return data.map((d) {
      final tierStr = d['tier'] as String;
      final tier = switch (tierStr) {
        'HIGH' => RiskTier.high,
        'ELEVATED' => RiskTier.elevated,
        _ => RiskTier.low,
      };
      return District(
        id: (d['district'] as String).toLowerCase().replaceAll(' ', '_'),
        name: d['district'] as String,
        riskTier: tier,
        probability: (d['probability'] as num).toDouble(),
        lastUpdated: DateTime.now(),
      );
    }).toList();
  }
}
