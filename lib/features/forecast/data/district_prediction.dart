enum RiskTier { high, elevated, low }

enum FoodSecurityFlag { priority, highRainfall, monitor, normal }

enum PlantingReadiness { favorable, marginal, delay, unknown }

class DistrictPrediction {
  final String district;
  final String dekad;
  final double probability;
  final RiskTier tier;
  final double? ndviVim;      // 0..1, higher = greener pasture
  final double? ndviViq;      // % anomaly (100 = average)
  final FoodSecurityFlag foodSecurity;
  final String? ndviDate;
  final double? rfh;          // 10-day rainfall (mm)
  final double? r1q;          // 1-month anomaly (%)
  final double? soilMoisture;
  final String? soilMoistureStatus;

  const DistrictPrediction({
    required this.district,
    required this.dekad,
    required this.probability,
    required this.tier,
    this.ndviVim,
    this.ndviViq,
    required this.foodSecurity,
    this.ndviDate,
    this.rfh,
    this.r1q,
    this.soilMoisture,
    this.soilMoistureStatus,
  });

  factory DistrictPrediction.fromJson(Map<String, dynamic> json) {
    final tierStr = (json['tier'] as String).toUpperCase();
    final tier = switch (tierStr) {
      'HIGH' => RiskTier.high,
      'ELEVATED' => RiskTier.elevated,
      _ => RiskTier.low,
    };

    final flagStr = (json['food_security_flag'] as String? ?? 'NORMAL').toUpperCase();
    final flag = switch (flagStr) {
      'PRIORITY' => FoodSecurityFlag.priority,
      'HIGH_RAINFALL' => FoodSecurityFlag.highRainfall,
      'MONITOR' => FoodSecurityFlag.monitor,
      _ => FoodSecurityFlag.normal,
    };

    return DistrictPrediction(
      district: json['district'] as String,
      dekad: json['dekad'] as String,
      probability: (json['probability'] as num).toDouble(),
      tier: tier,
      ndviVim: (json['ndvi_vim'] as num?)?.toDouble(),
      ndviViq: (json['ndvi_viq'] as num?)?.toDouble(),
      foodSecurity: flag,
      ndviDate: json['ndvi_date'] as String?,
      rfh: (json['rfh'] as num?)?.toDouble(),
      r1q: (json['r1q'] as num?)?.toDouble(),
      soilMoisture: (json['soil_moisture'] as num?)?.toDouble(),
      soilMoistureStatus: json['soil_moisture_status'] as String?,
    );
  }

  // Human-readable tier label
  String get tierLabel => switch (tier) {
    RiskTier.high => 'HIGH',
    RiskTier.elevated => 'ELEVATED',
    RiskTier.low => 'LOW',
  };

  // Human-readable food security label
  String get foodSecurityLabel => switch (foodSecurity) {
    FoodSecurityFlag.priority => 'PRIORITY',
    FoodSecurityFlag.highRainfall => 'HIGH RAINFALL',
    FoodSecurityFlag.monitor => 'MONITOR',
    FoodSecurityFlag.normal => 'NORMAL',
  };

  // Pasture description
  String get pastureDescription {
    if (ndviViq == null) return 'No vegetation data';
    final pct = ndviViq!.toStringAsFixed(0);
    if (ndviViq! > 110) return 'Pasture: $pct% of avg (greener)';
    if (ndviViq! >= 90) return 'Pasture: $pct% of avg (normal)';
    return 'Pasture: $pct% of avg (drier)';
  }

  // Planting readiness derived from rainfall + tier
  PlantingReadiness get plantingReadiness {
    if (rfh == null) return PlantingReadiness.unknown;
    if (tier == RiskTier.high || rfh! < 10) return PlantingReadiness.delay;
    if (tier == RiskTier.elevated || rfh! < 20) return PlantingReadiness.marginal;
    return PlantingReadiness.favorable;
  }

  String get plantingAdvice => switch (plantingReadiness) {
    PlantingReadiness.favorable =>
      'Favorable planting window. Sorghum, cowpeas, millet, maize all viable.',
    PlantingReadiness.marginal =>
      'Marginal window. Plant short-season Segaolane sorghum or pearl millet. Use moisture-conservation tillage.',
    PlantingReadiness.delay =>
      'Delay planting. Soil too dry. Wait for a soaking dekadal rain (≥20mm) before planting.',
    PlantingReadiness.unknown =>
      'Insufficient rainfall data for this dekad.',
  };
}
