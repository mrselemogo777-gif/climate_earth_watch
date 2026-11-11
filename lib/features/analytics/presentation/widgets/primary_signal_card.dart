import 'package:flutter/material.dart';
import '../../../../core/design/tokens/spacing.dart';
import '../../../../core/models/prediction.dart';

class PrimarySignalCard extends StatelessWidget {
  final Prediction prediction;
  const PrimarySignalCard({super.key, required this.prediction});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final belowThreshold = prediction.lagged3moRatio < prediction.confirmationLagMax;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PRIMARY SIGNAL', style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.w700, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6))),
          const SizedBox(height: AppSpacing.sm),
          Text(prediction.primarySignalSentence, style: theme.textTheme.titleLarge?.copyWith(height: 1.35)),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(belowThreshold ? Icons.warning_amber_rounded : Icons.check_circle_outline, size: 16, color: belowThreshold ? Colors.orange : Colors.green),
              const SizedBox(width: 6),
              Text(belowThreshold ? 'Below confirmation threshold' : 'Above confirmation threshold', style: theme.textTheme.bodyMedium?.copyWith(color: belowThreshold ? Colors.orange.shade800 : Colors.green.shade700, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
