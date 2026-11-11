import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../../core/models/district.dart';
import '../../analytics/presentation/analytics_screen.dart';
import '../data/map_repository.dart';
import 'bloc/map_bloc.dart';
import 'widgets/date_scrubber.dart';
import 'widgets/district_polygon_layer.dart';
import 'widgets/freshness_badge.dart';
import 'widgets/map_legend.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MapBloc(repository: MapRepository())..add(LoadMap()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Botswana Risk Map')),
        body: BlocBuilder<MapBloc, MapState>(
          builder: (context, state) {
            if (state is MapLoading || state is MapInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is MapError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            if (state is MapLoaded) {
              return _MapContent(state: state);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _MapContent extends StatelessWidget {
  final MapLoaded state;
  const _MapContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final ruralDistricts = state.boundaries.where((b) => _isRural(b.name)).toList();
    final urbanDistricts = state.boundaries.where((b) => !_isRural(b.name)).toList();

    return Stack(
      children: [
        KeyedSubtree(
          key: ValueKey('map-${state.version}'),
          child: FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(-22.3, 24.7),
              initialZoom: 5.8,
              minZoom: 4,
              maxZoom: 10,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'bw.climateearthwatch.app',
              ),
              ...ruralDistricts.map((b) => DistrictPolygonLayer(
                    key: ValueKey('${b.name}-${state.version}'),
                    rings: b.rings,
                    districtName: b.name,
                    prediction: state.predictions[b.name],
                    version: state.version,
                  )),
              ...urbanDistricts.map((b) => DistrictPolygonLayer(
                    key: ValueKey('${b.name}-urban'),
                    rings: b.rings,
                    districtName: b.name,
                    prediction: null,
                    version: state.version,
                  )),
            ],
          ),
        ),
        Positioned(
          top: AppSpacing.md,
          right: AppSpacing.md,
          child: FreshnessBadge(dekadLabel: _fmt(state.selectedDate)),
        ),
        const Positioned(
          top: AppSpacing.md,
          left: AppSpacing.md,
          child: MapLegend(),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: DekadDropdown(
            minDate: state.availableRange.start,
            maxDate: state.availableRange.end,
            selectedDate: state.selectedDate,
            isRefreshing: state.isRefreshing,
            onChanged: (d) => context.read<MapBloc>().add(ChangeDekad(d)),
          ),
        ),
        Positioned(
          bottom: 130,
          right: AppSpacing.md,
          child: FloatingActionButton(
            heroTag: 'district-list',
            onPressed: () => _showDistrictPicker(context),
            child: const Icon(Icons.list),
          ),
        ),
      ],
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

  bool _isRural(String name) {
    const rural = {
      'CENTRAL', 'CHOBE', 'GHANZI', 'KGALAGADI', 'KGATLENG',
      'KWENENG', 'NORTH EAST', 'NORTH WEST', 'SOUTH EAST', 'SOUTHERN',
    };
    return rural.contains(name);
  }

  void _showDistrictPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Tap a district', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          ...state.boundaries.where((b) => _isRural(b.name)).map((b) {
            final pred = state.predictions[b.name];
            return ListTile(
              title: Text(b.name),
              subtitle: pred != null
                  ? Text('${(pred.probability * 100).toStringAsFixed(1)}% probability')
                  : null,
              trailing: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: pred == null
                      ? Colors.grey
                      : switch (pred.riskTier) {
                          RiskTier.high => Colors.red,
                          RiskTier.elevated => Colors.orange,
                          RiskTier.low => Colors.green,
                        },
                  shape: BoxShape.circle,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AnalyticsScreen(
                      districtId: b.name.toLowerCase().replaceAll(' ', '_'),
                      districtName: b.name,
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }
}
