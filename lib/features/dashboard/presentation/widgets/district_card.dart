import 'package:flutter/material.dart';
import '../../../../core/design/tokens/colors.dart';
import '../../../../core/design/tokens/spacing.dart';
import '../../../../core/models/district.dart';

class DistrictCard extends StatelessWidget {
  final District district;
  final VoidCallback onTap;

  const DistrictCard({super.key, required this.district, required this.onTap});

  Color get _tierColor => switch (district.riskTier) {
        RiskTier.high => AppColors.riskHigh,
        RiskTier.elevated => AppColors.riskElevated,
        RiskTier.low => AppColors.riskLow,
      };

  String get _tierLabel => switch (district.riskTier) {
        RiskTier.high => 'HIGH RISK',
        RiskTier.elevated => 'ELEVATED',
        RiskTier.low => 'LOW RISK',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      district.name,
                      style: theme.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: _tierColor, shape: BoxShape.circle),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _tierLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: _tierColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${(district.probability * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 32),
              ),
              Text(
                'Drought probability',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
