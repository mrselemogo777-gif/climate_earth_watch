import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Dataset & Model')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // --- WORST YEARS CHART ---
          _sectionTitle(context, 'Top 10 Worst Drought Years', 'Ranked by severe/extreme dekad count'),
          const SizedBox(height: AppSpacing.md),
          _worstYearsChart(context),
          const SizedBox(height: AppSpacing.lg),

          // --- VULNERABILITY CHART ---
          _sectionTitle(context, 'Most Exposed Districts', 'Historical drought frequency (1983–2026)'),
          const SizedBox(height: AppSpacing.md),
          _vulnerabilityChart(context),
          const SizedBox(height: AppSpacing.lg),

          // --- EL NIÑO / ENSO SECTION ---
          _sectionTitle(context, 'The El Niño Effect (ENSO)', 'How the Pacific Ocean drives Botswana droughts'),
          const SizedBox(height: AppSpacing.md),
          _ensoSection(context, theme),

          const SizedBox(height: AppSpacing.xl),

          // --- ABOUT SECTION ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ABOUT BOTSWANA CLIMATE EARTH WATCH',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      color: theme.colorScheme.primary,
                    )),
                const SizedBox(height: 8),
                Text('Water-Energy-Food Nexus decision support for Botswana\'s agricultural sector.',
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey.shade600)),
                const SizedBox(height: 16),

                _aboutItem(theme, 'Data Sources',
                    'CHIRPS v2 (rainfall), Sentinel-2 (NDVI), ERA5-Land (soil moisture), Open-Meteo (THI & 10-day forecast), NASA FIRMS (fires), NASA POWER (solar irradiance).'),
                const SizedBox(height: 12),

                _aboutItem(theme, 'Machine Learning',
                    'XGBoost + Random Forest ensemble. 31 features (30 lagged rainfall + NOAA ONI). F1: 82.35%, Precision: 84.42%, Recall: 80.38%. Leakage-audited and validated on 2015/16 & 2018/19 El Niño droughts.'),
                const SizedBox(height: 12),

                _aboutItem(theme, 'Features',
                    'Drought ML classification, THI heat stress alerts, polygon-filtered fire detection, 10-day rainfall forecasts, solar borehole sizing (hydraulic physics), offline field reports, and IPCC-Aligned Resilience Index PDF reports.'),
                const SizedBox(height: 12),

                _aboutItem(theme, 'Architecture',
                    'Flutter (offline-first mobile) + FastAPI (Python backend on Render) + GitHub Actions (automated satellite data pipeline).'),
                const SizedBox(height: 12),

                _aboutItem(theme, 'Limitations',
                    'Sentinel-2 is optical and subject to cloud cover during rainy season. Carbon estimates use IPCC Tier-1 defaults, not verified carbon credits. Solar irradiance uses regional NASA POWER grids (~50km resolution).'),
                const SizedBox(height: 16),
                Text('© 2027 Botswana Climate Earth Watch · All Rights Reserved',
                    style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey.shade500)),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _worstYearsChart(BuildContext context) {
    final data = [
      ('2023', 121.0), ('1992', 108.0), ('1994', 99.0),
      ('2019', 82.0), ('1987', 79.0), ('2013', 76.0),
      ('2024', 72.0), ('1982', 69.0), ('2015', 69.0), ('2018', 67.0),
    ];
    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 130,
          barGroups: data.asMap().entries.map((e) {
            return BarChartGroupData(x: e.key, barRods: [
              BarChartRodData(
                toY: e.value.$2,
                color: AppColors.riskHigh,
                width: 16,
                borderRadius: BorderRadius.circular(4),
              ),
            ]);
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= data.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(data[i].$1, style: const TextStyle(fontSize: 10)),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _vulnerabilityChart(BuildContext context) {
    final data = [
      ('North West', 13.5), ('Ghanzi', 12.6), ('North East', 11.7),
      ('South East', 11.3), ('Chobe', 10.7), ('Central', 10.1),
      ('Kweneng', 9.2), ('Southern', 8.7), ('Kgalagadi', 8.0), ('Kgatleng', 7.1),
    ];
    return Column(
      children: data.map((d) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(width: 90, child: Text(d.$1, style: const TextStyle(fontSize: 12))),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: d.$2 / 15,
                    minHeight: 16,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(
                      d.$2 > 11 ? AppColors.riskHigh : d.$2 > 9 ? AppColors.riskElevated : AppColors.riskLow,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(width: 40, child: Text('${d.$2}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _ensoSection(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Explanation
        Text(
          'Botswana\'s rainfall is strongly influenced by the El Niño-Southern Oscillation (ENSO). When the Pacific Ocean warms (El Niño), Botswana tends to experience below-average rainfall and higher drought risk.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        
        // The numbers
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              _ensoRow(theme, 'Base Model (30 features)', '96.20% Accuracy', '81.20% F1'),
              const Divider(height: 24),
              _ensoRow(theme, 'ENSO-Enhanced (31 features)', '96.47% Accuracy', '82.35% F1', isHighlighted: true),
              const SizedBox(height: 8),
              Text(
                'Adding the NOAA ONI index improved recall by +1.18%. The model catches more real droughts without a precision penalty.',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppSpacing.md),
        
        // The source
        Row(
          children: [
            Icon(Icons.info_outline, size: 14, color: Colors.grey.shade600),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Source: NOAA Oceanic Niño Index (ONI), monthly data merged with CHIRPS rainfall dekads.',
                style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey.shade600),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _ensoRow(ThemeData theme, String title, String acc, String f1, {bool isHighlighted = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(acc, style: TextStyle(fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal, color: isHighlighted ? theme.colorScheme.primary : null)),
            Text(f1, style: theme.textTheme.bodySmall),
          ],
        ),
      ],
    );
  }


  Widget _aboutItem(ThemeData theme, String title, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(body, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey.shade600, height: 1.4)),
      ],
    );
  }
}