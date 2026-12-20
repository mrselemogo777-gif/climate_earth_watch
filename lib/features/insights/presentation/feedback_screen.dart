import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/config/api_config.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  String _waterStatus = 'Available';
  String _grassStatus = 'Healthy';
  bool _zeroTillage = false;
  bool _mulching = false;
  bool _kraalManure = false;
  final _notesController = TextEditingController();

  
  Future<void> _syncReports() async {
    final box = Hive.box('field_reports');
    if (box.isEmpty) return;

    final dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ));
    int synced = 0;

    for (var i = 0; i < box.length; i++) {
      final report = box.getAt(i);
      try {
        await dio.post('/report', data: {
          'water': report['water'],
          'grass': report['grass'],
          'zero_tillage': report['zero_tillage'] ?? false,
          'mulching': report['mulching'] ?? false,
          'kraal_manure': report['kraal_manure'] ?? false,
          'notes': report['notes'],
          'timestamp': report['timestamp'],
        });
        box.deleteAt(i); // Remove from local storage once synced
        synced++;
      } catch (e) {
        debugPrint('Sync failed: $e');
        break; // Stop if network fails, keep the rest offline
      }
    }

    if (mounted) {
      final msg = synced > 0
          ? 'Synced $synced reports to national database.'
          : 'No internet connection. Reports kept locally.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: synced > 0 ? AppColors.riskLow : AppColors.riskElevated),
      );
    }
  }

  void _submitReport() {
    final box = Hive.box('field_reports');
    box.add({
      'water': _waterStatus,
      'grass': _grassStatus,
      'zero_tillage': _zeroTillage,
      'mulching': _mulching,
      'kraal_manure': _kraalManure,
      'notes': _notesController.text,
      'timestamp': DateTime.now().toIso8601String(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Observation saved locally. Tap Sync to send to the national database.'),
        backgroundColor: AppColors.riskLow,
      ),
    );

    _notesController.clear();
    setState(() {
      _waterStatus = 'Available';
      _grassStatus = 'Healthy';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text(
            'Ground Truth Intelligence',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Help validate satellite data by submitting local observations. ',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 24),
          
          _buildDropdown('Water Availability', ['Available', 'Limited', 'None', 'Flooding'], _waterStatus, (val) => setState(() => _waterStatus = val!)),
          const SizedBox(height: 16),
          
          _buildDropdown('Pasture / Grass Condition', ['Healthy', 'Moderately Dry', 'Dry', 'Severely Degraded'], _grassStatus, (val) => setState(() => _grassStatus = val!)),
          const SizedBox(height: 16),
          
          TextField(
            controller: _notesController,
            maxLines: 2,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Additional notes (e.g., specific location details)',
              hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 24),
          
          const SizedBox(height: 16),
          const Text('Green Practices Applied', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
          CheckboxListTile(
            title: const Text('Zero-Tillage Applied', style: TextStyle(color: Colors.white, fontSize: 12)),
            value: _zeroTillage,
            onChanged: (v) => setState(() => _zeroTillage = v!),
            activeColor: AppColors.accentCyan,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            title: const Text('Mulching Applied', style: TextStyle(color: Colors.white, fontSize: 12)),
            value: _mulching,
            onChanged: (v) => setState(() => _mulching = v!),
            activeColor: AppColors.accentCyan,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            title: const Text('Kraal Manure Used', style: TextStyle(color: Colors.white, fontSize: 12)),
            value: _kraalManure,
            onChanged: (v) => setState(() => _kraalManure = v!),
            activeColor: AppColors.accentCyan,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _submitReport,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentCyan,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('SUBMIT REPORT', style: TextStyle(color: AppColors.primaryDeep, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
          ),
          
          
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _syncReports,
                  icon: const Icon(Icons.cloud_upload, color: AppColors.accentCyan),
                  label: const Text('Sync', style: TextStyle(color: AppColors.accentCyan)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.accentCyan),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Share.share('PULA WATCH ALERT: Drought conditions are being monitored in your district. Please conserve water.');
                  },
                  icon: const Icon(Icons.chat, color: Color(0xFF25D366)), // WhatsApp green
                  label: const Text('WhatsApp', style: TextStyle(color: Color(0xFF25D366))),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF25D366)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Text('Saved Observations', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),

          const SizedBox(height: 12),
          
          ValueListenableBuilder(
            valueListenable: Hive.box('field_reports').listenable(),
            builder: (context, Box box, _) {
              if (box.isEmpty) return const Text('No reports submitted yet.', style: TextStyle(color: Colors.white54, fontSize: 12));
              return Column(
                children: box.values.map((report) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.check_circle, color: AppColors.accentCyan, size: 20),
                    title: Text('Water: ${report['water']} | Grass: ${report['grass']}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                    subtitle: Text(report['timestamp'].toString().substring(0, 16), style: const TextStyle(color: Colors.white54, fontSize: 10)),
                  ),
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> options, String value, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          dropdownColor: AppColors.surface,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
