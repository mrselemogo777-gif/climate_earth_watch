class RainfallForecast {
  final String district;
  final double forecastMm;
  final double baselineMm;
  final double anomalyPct;
  final String status;

  RainfallForecast({
    required this.district,
    required this.forecastMm,
    required this.baselineMm,
    required this.anomalyPct,
    required this.status,
  });

  factory RainfallForecast.fromJson(Map<String, dynamic> json) {
    return RainfallForecast(
      district: json['district'] as String? ?? '',
      forecastMm: (json['forecast_mm'] as num?)?.toDouble() ?? 0.0,
      baselineMm: (json['baseline_mm'] as num?)?.toDouble() ?? 0.0,
      anomalyPct: (json['anomaly_pct'] as num?)?.toDouble() ?? 100.0,
      status: json['status'] as String? ?? 'NORMAL',
    );
  }
}
