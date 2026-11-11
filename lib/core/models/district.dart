import 'package:equatable/equatable.dart';

enum RiskTier { high, elevated, low }

class District extends Equatable {
  final String id;
  final String name;
  final RiskTier riskTier;
  final double probability;
  final DateTime lastUpdated;

  const District({
    required this.id,
    required this.name,
    required this.riskTier,
    required this.probability,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [id, name, riskTier, probability, lastUpdated];
}
