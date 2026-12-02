import 'package:flutter/material.dart';
import '../../../../core/design/tokens/colors.dart';
import '../../data/district_prediction.dart';

class FoodSecurityBanner extends StatelessWidget {
  final List<DistrictPrediction> predictions;

  const FoodSecurityBanner({super.key, required this.predictions});

  @override
  Widget build(BuildContext context) {
    final priority = predictions
        .where((p) => p.foodSecurity == FoodSecurityFlag.priority)
        .toList();

    if (priority.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.riskLow.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.riskLow.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.riskLow, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FOOD SECURITY: ALL CLEAR',
                    style: TextStyle(
                      color: AppColors.riskLow,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'No districts currently flagged as PRIORITY.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.riskHigh.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.riskHigh, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.priority_high, color: AppColors.riskHigh, size: 20),
              const SizedBox(width: 8),
              Text(
                '${priority.length} PRIORITY ${priority.length == 1 ? "DISTRICT" : "DISTRICTS"}',
                style: const TextStyle(
                  color: AppColors.riskHigh,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'High rainfall risk AND dry pasture. Immediate humanitarian review required.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: priority
                .map((p) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.riskHigh.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.riskHigh.withValues(alpha: 0.6)),
                      ),
                      child: Text(
                        p.district,
                        style: const TextStyle(
                          color: AppColors.riskHigh,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}
