import 'package:flutter/material.dart';
import '../../../../core/design/tokens/colors.dart';
import '../../../../core/models/district.dart';

class RiskBadge extends StatelessWidget {
  final RiskTier tier;
  final double threshold;
  final String operatingPoint;
  final VoidCallback onTap;

  const RiskBadge({super.key, required this.tier, required this.threshold, required this.operatingPoint, required this.onTap});

  Color get _color => switch (tier) {
        RiskTier.high => AppColors.riskHigh,
        RiskTier.elevated => AppColors.riskElevated,
        RiskTier.low => AppColors.riskLow,
      };

  String get _label => switch (tier) {
        RiskTier.high => 'HIGH CONFIDENCE',
        RiskTier.elevated => 'ELEVATED',
        RiskTier.low => 'LOW RISK',
      };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _color.withValues(alpha: 0.12),
            border: Border.all(color: _color, width: 1.5),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: _color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(_label, style: TextStyle(color: _color, fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(width: 8),
              Text('· $operatingPoint (${threshold.toStringAsFixed(2)})', style: TextStyle(color: _color.withValues(alpha: 0.8), fontSize: 12)),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: _color, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
