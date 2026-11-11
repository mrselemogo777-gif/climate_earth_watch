import '../../../core/models/district.dart';

class DashboardRepository {
  Future<List<District>> getDistricts() async {
    // Simulates network delay — will be replaced with real API in Stage 7
    await Future.delayed(const Duration(milliseconds: 800));

    final now = DateTime.now();
    return [
      District(id: 'central', name: 'Central', riskTier: RiskTier.elevated, probability: 0.72, lastUpdated: now),
      District(id: 'gaborone', name: 'Gaborone', riskTier: RiskTier.low, probability: 0.31, lastUpdated: now),
      District(id: 'ghanzi', name: 'Ghanzi', riskTier: RiskTier.high, probability: 0.84, lastUpdated: now),
      District(id: 'kgalagadi', name: 'Kgalagadi', riskTier: RiskTier.high, probability: 0.91, lastUpdated: now),
      District(id: 'kgatleng', name: 'Kgatleng', riskTier: RiskTier.low, probability: 0.28, lastUpdated: now),
      District(id: 'kweneng', name: 'Kweneng', riskTier: RiskTier.elevated, probability: 0.68, lastUpdated: now),
      District(id: 'north_east', name: 'North East', riskTier: RiskTier.low, probability: 0.22, lastUpdated: now),
      District(id: 'north_west', name: 'North West', riskTier: RiskTier.low, probability: 0.41, lastUpdated: now),
      District(id: 'southern', name: 'Southern', riskTier: RiskTier.elevated, probability: 0.77, lastUpdated: now),
      District(id: 'south_east', name: 'South East', riskTier: RiskTier.low, probability: 0.35, lastUpdated: now),
    ];
  }
}
