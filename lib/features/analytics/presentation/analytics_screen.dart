import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../../core/models/prediction.dart';
import '../data/analytics_repository.dart';
import 'bloc/analytics_bloc.dart';
import 'widgets/primary_signal_card.dart';
import 'widgets/risk_badge.dart';

class AnalyticsScreen extends StatelessWidget {
  final String districtId;
  final String districtName;
  const AnalyticsScreen({super.key, required this.districtId, required this.districtName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnalyticsBloc(repository: AnalyticsRepository())..add(LoadPrediction(districtId, districtName)),
      child: Scaffold(
        appBar: AppBar(title: Text(districtName)),
        body: BlocBuilder<AnalyticsBloc, AnalyticsState>(
          builder: (context, state) {
            if (state is AnalyticsLoading || state is AnalyticsInitial) return const Center(child: CircularProgressIndicator());
            if (state is AnalyticsError) return Center(child: Text('Error: ${state.message}'));
            if (state is AnalyticsLoaded) return _LoadedView(prediction: state.prediction);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  final Prediction prediction;
  const _LoadedView({required this.prediction});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${prediction.year} · Dekad ${prediction.dekad}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Text('ONI ${prediction.ensoOni >= 0 ? "+" : ""}${prediction.ensoOni.toStringAsFixed(1)}', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('${(prediction.probability * 100).toStringAsFixed(0)}%', style: theme.textTheme.displayLarge?.copyWith(fontSize: 64, height: 1)),
          Text('Drought probability', style: theme.textTheme.bodyLarge?.copyWith(color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6))),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: RiskBadge(
              tier: prediction.tier,
              threshold: prediction.thresholdUsed,
              operatingPoint: prediction.operatingPoint,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feature breakdown coming in Stage 7')));
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimarySignalCard(prediction: prediction),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15))),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Expanded(child: Text('Decision-support only. Human review required before action.', style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7)))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
