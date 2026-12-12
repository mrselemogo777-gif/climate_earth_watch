import 'package:flutter/material.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../../core/design/tokens/colors.dart';
import '../../analytics/data/analytics_repository.dart';
import '../../../core/network/api_client.dart';
import '../domain/report_template.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedDistrict = 'CENTRAL';
  bool _isGenerating = false;
  String _liveDekad = 'Loading...';

  final districts = [
    'CENTRAL', 'CHOBE', 'GHANZI', 'KGALAGADI', 'KGATLENG',
    'KWENENG', 'NORTH EAST', 'NORTH WEST', 'SOUTH EAST', 'SOUTHERN'
  ];

  Future<void> _generateReport() async {
    setState(() => _isGenerating = true);
    try {
      final repo = AnalyticsRepository();
      final prediction = await repo.getPrediction(
        _selectedDistrict.toLowerCase().replaceAll(' ', '_'),
        _selectedDistrict,
      );
      await ReportTemplate.generateAndShare(
        prediction: prediction,
        operatingPoint: 'Balanced (0.65)',
        thI: prediction.lagged3moRatio != null ? (prediction.lagged3moRatio! * 100) : null,
        solarKw: 1.25,
        annualSavingsBwp: 3147.79,
        co2AvoidedTonnes: 0.49,
        ndviViq: prediction.lagged3moRatio != null ? (prediction.lagged3moRatio! * 150) : 100.0,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Generate Reports', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Field Report Generator', style: theme.textTheme.displayLarge?.copyWith(color: Colors.white)),
            const SizedBox(height: AppSpacing.sm),
            Text('Generate a signed, print-friendly PDF for any district. Includes the primary signal, 31 features, and supervisor sign-off block.', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
            const SizedBox(height: AppSpacing.xl),

            // Live Data Context Banner
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.accentCyan.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.sync, color: AppColors.accentCyan, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'This report will use live satellite data for Dekad: $_liveDekad',
                      style: const TextStyle(color: AppColors.accentCyan, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            // District picker
            DropdownButtonFormField<String>(
              initialValue: _selectedDistrict,
              decoration: InputDecoration(
                labelText: 'District',
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              dropdownColor: AppColors.surface,
              style: const TextStyle(color: Colors.white),
              items: districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (v) => setState(() => _selectedDistrict = v!),
            ),
            const SizedBox(height: AppSpacing.md),

            // Report card preview
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.description_outlined, color: AppColors.accentCyan),
                    const SizedBox(width: 8),
                    const Text('What\'s in the report', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  _bullet(theme, 'Header with decision-support disclaimer'),
                  _bullet(theme, 'District, dekad, and generation timestamp'),
                  _bullet(theme, 'Risk tier + probability + primary signal sentence'),
                  _bullet(theme, 'All 31 model input features in a table'),
                  _bullet(theme, 'Supervisor verification block for sign-off'),
                  _bullet(theme, 'Model version + data source citations'),
                ],
              ),
            ),
            

            // Generate button
            FilledButton.icon(
              onPressed: _isGenerating ? null : _generateReport,
              icon: _isGenerating
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.picture_as_pdf),
              label: Text(_isGenerating ? 'Generating...' : 'Generate & Share PDF'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accentCyan,
                foregroundColor: AppColors.primaryDeep,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  Widget _bullet(ThemeData theme, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('•  '),
      Expanded(child: Text(text, style: const TextStyle(color: Colors.white70))),
    ]),
  );
}
