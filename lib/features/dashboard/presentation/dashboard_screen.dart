import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/design/tokens/spacing.dart';
import '../data/dashboard_repository.dart';
import 'bloc/dashboard_bloc.dart';
import 'widgets/district_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = DashboardRepository();
    return BlocProvider(
      create: (_) => DashboardBloc(repository: repo)..add(LoadDistricts()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Botswana Districts')),
        body: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoading || state is DashboardInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is DashboardError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            if (state is DashboardLoaded) {
              return GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.05,
                ),
                itemCount: state.districts.length,
                itemBuilder: (context, i) {
                  final d = state.districts[i];
                  return DistrictCard(
                    district: d,
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${d.name} — analytics in Stage 6')),
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
