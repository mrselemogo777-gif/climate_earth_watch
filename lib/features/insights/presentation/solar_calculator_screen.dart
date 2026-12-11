import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/config/api_config.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';

class SolarCalculatorScreen extends StatefulWidget {
  const SolarCalculatorScreen({super.key});

  @override
  State<SolarCalculatorScreen> createState() => _SolarCalculatorScreenState();
}

class _SolarCalculatorScreenState extends State<SolarCalculatorScreen> {
  String _preset = 'Cattle Post (Moraka)';
  double _quantity = 100; // 100 cattle
  double _boreholeDepth = 80;
  bool _loading = false;
  Map<String, dynamic>? _result;
  String? _error;

  final Dio _dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));

  // Preset logic
  double get _litersPerUnit {
    if (_preset == 'Cattle Post (Moraka)') return 50.0;
    if (_preset == 'Smallstock (Goats/Sheep)') return 8.0;
    return 40000.0; // Drip irrigation per hectare
  }

  String get _unitLabel {
    if (_preset == 'Cattle Post (Moraka)') return 'head of cattle';
    if (_preset == 'Smallstock (Goats/Sheep)') return 'goats/sheep';
    return 'hectares';
  }

  double get _dailyLiters => _quantity * _litersPerUnit;

  Future<void> _calculate() async {
    setState(() { _loading = true; _error = null; _result = null; });
    try {
      final res = await _dio.post('/solar-borehole', data: {
        'district': 'CENTRAL', // We can make this dynamic later
        'daily_water_liters': _dailyLiters,
        'borehole_depth_m': _boreholeDepth,
        'peak_sun_hours': 6.1, // Botswana average
      });
      setState(() => _result = res.data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Solar Borehole Sizing',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Calculate the solar pump needed to secure water for your livestock or crops.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
          const SizedBox(height: 24),

          // Preset Dropdown
          const Text('Water Use Profile', style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _preset,
            dropdownColor: AppColors.surface,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            items: ['Cattle Post (Moraka)', 'Smallstock (Goats/Sheep)', 'Drip Irrigation'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
            onChanged: (v) => setState(() { _preset = v!; _quantity = v == 'Drip Irrigation' ? 1 : 100; }),
          ),
          const SizedBox(height: 16),

          // Slider
          Text('Number of $_unitLabel: ${_quantity.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Slider(
            value: _quantity,
            min: _preset == 'Drip Irrigation' ? 1 : 10,
            max: _preset == 'Drip Irrigation' ? 50 : 1000,
            divisions: _preset == 'Drip Irrigation' ? 49 : 99,
            activeColor: AppColors.accentCyan,
            onChanged: (v) => setState(() => _quantity = v),
          ),
          const SizedBox(height: 8),

          // Borehole Depth
          Text('Borehole Depth: ${_boreholeDepth.toStringAsFixed(0)} m', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Slider(
            value: _boreholeDepth,
            min: 20,
            max: 200,
            divisions: 18,
            activeColor: AppColors.accentTeal,
            onChanged: (v) => setState(() => _boreholeDepth = v),
          ),
          const SizedBox(height: 16),

          // Daily Water Need
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.accentCyan.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Daily Water Need:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text('${_dailyLiters.toStringAsFixed(0)} Liters', style: const TextStyle(color: AppColors.accentCyan, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Calculate Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _calculate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentCyan,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _loading 
                  ? const CircularProgressIndicator(color: AppColors.primaryDeep)
                  : const Text('CALCULATE SOLAR REQUIREMENTS', style: TextStyle(color: AppColors.primaryDeep, fontWeight: FontWeight.w800)),
            ),
          ),

          const SizedBox(height: 24),

          if (_error != null)
            Text('Error: $_error', style: const TextStyle(color: AppColors.riskHigh)),

          if (_result != null) ...[
            const Text('Recommended System', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _resultCard('Solar Array Size', '${_result!["recommended_solar_kw"]} kW', Icons.solar_power),
            _resultCard('Pump Size', '${_result!["recommended_pump_hp"]} HP', Icons.water_damage),
            _resultCard('Annual Diesel Saved', '${(_result!["daily_diesel_saved_liters"] * 365).toStringAsFixed(0)} Liters', Icons.local_gas_station),
            _resultCard('Annual Savings', 'P ${_result!["annual_savings_bwp"].toStringAsFixed(0)}', Icons.attach_money),
            _resultCard('Annual CO₂ Avoided', '${_result!["annual_co2_avoided_tonnes_est"]} tonnes', Icons.eco),
            const SizedBox(height: 8),
            const Text('*Estimates use IPCC Tier-1 diesel displacement factors and NASA POWER solar irradiance.', style: TextStyle(color: Colors.white38, fontSize: 10)),
          ],
        ],
      ),
    );
  }

  Widget _resultCard(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accentTeal, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12))),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}
