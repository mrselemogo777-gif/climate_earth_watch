import 'package:flutter/material.dart';
import '../../../../core/design/tokens/colors.dart';
import '../../data/district_prediction.dart';

class DistrictPredictionCard extends StatelessWidget {
  final DistrictPrediction prediction;

  const DistrictPredictionCard({super.key, required this.prediction});

  Color get _tierColor => switch (prediction.tier) {
    RiskTier.high => AppColors.riskHigh,
    RiskTier.elevated => AppColors.riskElevated,
    RiskTier.low => AppColors.riskLow,
  };

  Color get _foodSecurityColor => switch (prediction.foodSecurity) {
    FoodSecurityFlag.priority => AppColors.riskHigh,
    FoodSecurityFlag.highRainfall => AppColors.riskElevated,
    FoodSecurityFlag.monitor => const Color(0xFFFFD54F),
    FoodSecurityFlag.normal => AppColors.riskLow,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _tierColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: _tierColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prediction.district,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _tierColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        prediction.tierLabel,
                        style: TextStyle(
                          color: _tierColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _foodSecurityColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        prediction.foodSecurityLabel,
                        style: TextStyle(
                          color: _foodSecurityColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            '${(prediction.probability * 100).toStringAsFixed(2)}%',
            style: TextStyle(
              color: _tierColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
