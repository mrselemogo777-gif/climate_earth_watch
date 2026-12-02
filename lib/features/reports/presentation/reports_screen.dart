import 'package:flutter/material.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../analytics/data/analytics_repository.dart';
import '../domain/report_template.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedDistrict = 'CENTRAL';
  bool _isGenerating = false;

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
      appBar: AppBar(title: const Text('Generate Reports')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Field Report Generator', style: theme.textTheme.displayLarge),
            const SizedBox(height: AppSpacing.sm),
            Text('Generate a signed, print-friendly PDF for any district. Includes the primary signal, 31 features, and supervisor sign-off block.', style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xl),

            // District picker
            DropdownButtonFormField<String>(
              initialValue: _selectedDistrict,
              decoration: const InputDecoration(
                labelText: 'District',
                border: OutlineInputBorder(),
              ),
              items: districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (v) => setState(() => _selectedDistrict = v!),
            ),
            const SizedBox(height: AppSpacing.md),

            // Report card preview
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.description_outlined, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text('What\'s in the report', style: theme.textTheme.titleMedium),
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
            const Spacer(),

            // Generate button
            FilledButton.icon(
              onPressed: _isGenerating ? null : _generateReport,
              icon: _isGenerating
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.picture_as_pdf),
              label: Text(_isGenerating ? 'Generating...' : 'Generate & Share PDF'),
              style: FilledButton.styleFrom(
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
      Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
    ]),
  );
}
