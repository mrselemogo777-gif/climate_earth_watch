enum AdvisoryLevel { normal, watch, warning, critical }

class AgriculturalAdvisory {
  final AdvisoryLevel level;
  final String title;
  final String message;
  final List<String> actions;

  const AgriculturalAdvisory({
    required this.level,
    required this.title,
    required this.message,
    required this.actions,
  });
}

AgriculturalAdvisory generateLivestockAdvisory(Map<String, dynamic> forecast) {
  final tier = (forecast['tier'] ?? '').toString().toUpperCase();
  final ndvi = (forecast['ndvi_viq'] as num?)?.toDouble() ?? 100.0;
  final soilMoistureStatus = (forecast['soil_moisture_status'] ?? 'UNKNOWN').toString().toUpperCase();

  if (tier == 'HIGH' && (ndvi < 100.0 || soilMoistureStatus == 'DRY')) {
    return const AgriculturalAdvisory(
      level: AdvisoryLevel.critical,
      title: 'URGENT: Pasture stress detected',
      message: 'High drought risk coincides with deteriorating vegetation or dry soil conditions.',
      actions: [
        'Assess grazing availability.',
        'Check livestock body condition.',
        'Review supplementary feed requirements.',
        'Consult an agricultural extension officer.',
      ],
    );
  }

  if (tier == 'HIGH') {
    return const AgriculturalAdvisory(
      level: AdvisoryLevel.warning,
      title: 'HIGH DROUGHT RISK',
      message: 'Prepare livestock and agricultural contingency plans.',
      actions: [
        'Monitor pasture conditions.',
        'Review available water resources.',
        'Prepare supplementary feeding options.',
      ],
    );
  }

  if (tier == 'ELEVATED' || soilMoistureStatus == 'DRY') {
    return const AgriculturalAdvisory(
      level: AdvisoryLevel.watch,
      title: 'DROUGHT WATCH',
      message: 'Monitor rainfall, vegetation, and soil moisture closely.',
      actions: [
        'Review planting plans.',
        'Monitor grazing conditions.',
        'Prepare for possible rainfall deficits.',
      ],
    );
  }

  return const AgriculturalAdvisory(
    level: AdvisoryLevel.normal,
    title: 'NORMAL CONDITIONS',
    message: 'Current climate indicators suggest relatively low risk.',
    actions: [
      'Continue routine monitoring.',
      'Maintain normal agricultural practices.',
    ],
  );
}
