import 'package:flutter/material.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../../core/models/district.dart';
import '../../../core/models/prediction.dart';
import '../../../core/network/api_client.dart';

class DistrictDetailScreen extends StatefulWidget {
  final String districtId;
  final String districtName;

  const DistrictDetailScreen({
    super.key,
    required this.districtId,
    required this.districtName,
  });

  @override
  State<DistrictDetailScreen> createState() => _DistrictDetailScreenState();
}

class _DistrictDetailScreenState extends State<DistrictDetailScreen> {
  final ApiClient _client = ApiClient();
  Prediction? _prediction;
  bool _loading = false;
  String? _error;

  int _selectedYear = 2026;
  int _selectedMonth = 9;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dekadDate = DateTime(_selectedYear, _selectedMonth, 1);
      final dekadStr =
          '${dekadDate.year}-${dekadDate.month.toString().padLeft(2, '0')}-${dekadDate.day.toString().padLeft(2, '0')}';

      final response = await _client.classify(
        district: widget.districtId.toUpperCase().replaceAll('_', ' '),
        dekadDate: dekadStr,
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
                value: (f['value'] as num?)?.toDouble() ?? 0.0,
                isPrimary: f['is_primary'] as bool,
              ))
          .toList();

      if (!mounted) return;
      setState(() {
        _prediction = Prediction(
          districtId: widget.districtId,
          districtName: widget.districtName,
          year: response['year'] as int,
          dekad: response['dekad'] as int,
          tier: tier,
          probability: (response['probability'] as num).toDouble(),
          thresholdUsed: (response['threshold_used'] as num).toDouble(),
          operatingPoint: 'Balanced',
          lagged3moRatio: (response['lagged_3mo_ratio'] as num).toDouble(),
          confirmationLagMax: 0.72,
          ensoOni: featuresList.firstWhere((f) => f.name == 'enso_oni', orElse: () => const FeatureValue(name: 'enso_oni', group: 'Climate index', value: 0.0, isPrimary: false)).value,
          features: featuresList,
        );
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.districtName)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _selectedMonth,
                  decoration: const InputDecoration(
                    labelText: 'Month',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: List.generate(12, (i) => i + 1)
                      .map((m) => DropdownMenuItem(
                          value: m, child: Text(_months[m - 1])))
                      .toList(),
                  onChanged: (m) {
                    if (m == null) return;
                    setState(() => _selectedMonth = m);
                    _fetch();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _selectedYear,
                  decoration: const InputDecoration(
                    labelText: 'Year',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: List.generate(46, (i) => 2026 - i)
                      .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                      .toList(),
                  onChanged: (y) {
                    if (y == null) return;
                    setState(() => _selectedYear = y);
                    _fetch();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_loading)
            const Center(child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ))
          else if (_error != null)
            Text('Error: $_error', style: TextStyle(color: theme.colorScheme.error))
          else if (_prediction != null)
            _PredictionView(prediction: _prediction!),
        ],
      ),
    );
  }
}

class _PredictionView extends StatelessWidget {
  final Prediction prediction;
  const _PredictionView({required this.prediction});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tierColor = switch (prediction.tier) {
      RiskTier.high => const Color(0xFFC62828),
      RiskTier.elevated => const Color(0xFFF9A825),
      RiskTier.low => const Color(0xFF2E7D32),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${(prediction.probability * 100).toStringAsFixed(1)}%',
          style: theme.textTheme.displayLarge?.copyWith(fontSize: 64, height: 1, color: tierColor),
        ),
        Text(
          'Drought probability · ${prediction.year} Dekad ${prediction.dekad}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: tierColor.withValues(alpha: 0.12),
            border: Border.all(color: tierColor, width: 1.5),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10, height: 10,
                decoration: BoxDecoration(color: tierColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(prediction.tier.name.toUpperCase(),
                  style: TextStyle(color: tierColor, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PRIMARY SIGNAL',
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                  )),
              const SizedBox(height: AppSpacing.sm),
              Text(prediction.primarySignalSentence,
                  style: theme.textTheme.titleLarge?.copyWith(height: 1.35)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 16,
                  color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Decision-support only. Human review required before action.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 11,
                    color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
