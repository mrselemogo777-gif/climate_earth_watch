import 'package:flutter/material.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../analytics/presentation/analytics_screen.dart';
import '../../reports/presentation/reports_screen.dart';
import 'feedback_screen.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _selectedPill = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(gradient: AppColors.heroGradient),
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: AppColors.accentCyan.withValues(alpha: 0.6), blurRadius: 8)],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('INSIGHTS',
                        style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2.0)),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Food Security · Analytics · Reports · Feedback',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, height: 1.2)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
            color: AppColors.primaryDeep,
            child: Row(
              children: [
                _buildPill(0, 'FOOD SECURITY'),
                const SizedBox(width: 8),
                _buildPill(1, 'ANALYTICS'),
                const SizedBox(width: 8),
                _buildPill(2, 'REPORTS'),
                const SizedBox(width: 8),
                _buildPill(3, 'FEEDBACK'),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedPill,
              children: const [
                _FoodSecurityView(),
                AnalyticsScreen(),
                ReportsScreen(),
          FeedbackScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPill(int index, String label) {
    final isSelected = _selectedPill == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPill = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accentCyan : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.accentCyan : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primaryDeep : Colors.white.withValues(alpha: 0.7),
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FoodSecurityView extends StatelessWidget {
  const _FoodSecurityView();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryDeep,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.restaurant, size: 48, color: AppColors.riskLow.withValues(alpha: 0.6)),
              const SizedBox(height: AppSpacing.md),
              const Text('Food Security: All Clear',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'No districts currently flagged as PRIORITY. Priority alerts appear here when HIGH rainfall risk coincides with dry pasture.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
