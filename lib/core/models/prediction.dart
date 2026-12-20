import 'package:equatable/equatable.dart';
import 'district.dart';

class FeatureValue extends Equatable {
  final String name;
  final String group;
  final double value;
  final bool isPrimary;
  const FeatureValue({required this.name, required this.group, required this.value, required this.isPrimary});
  @override
  List<Object?> get props => [name, group, value, isPrimary];
}

class Prediction extends Equatable {
  final String districtId;
  final String districtName;
  final int year;
  final int dekad;
  final String dekadDate;
  final RiskTier tier;
  final double probability;
  final double thresholdUsed;
  final String operatingPoint;
  final double lagged3moRatio;
  final double confirmationLagMax;
  final double ensoOni;
  final List<FeatureValue> features;

  const Prediction({
    required this.districtId,
    required this.districtName,
    required this.year,
    required this.dekad,
    required this.dekadDate,
    required this.tier,
    required this.probability,
    required this.thresholdUsed,
    required this.operatingPoint,
    required this.lagged3moRatio,
    required this.confirmationLagMax,
    required this.ensoOni,
    required this.features,
  });

  String get primarySignalSentence {
    final pct = (lagged3moRatio * 100).toStringAsFixed(0);
    final thresh = (confirmationLagMax * 100).toStringAsFixed(0);
    return '3-month rainfall is $pct% of normal (threshold: $thresh%).';
  }

  @override
  List<Object?> get props => [districtId, year, dekad, dekadDate, tier, probability];
}
