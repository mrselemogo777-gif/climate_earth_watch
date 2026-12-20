import 'package:flutter/material.dart';
import '../design/tokens/colors.dart';

class OfflineMessage extends StatelessWidget {
  final String title;
  final String subtitle;

  const OfflineMessage({
    super.key,
    this.title = 'You are offline',
    this.subtitle = 'Connect to Wi-Fi or mobile data to sync live satellite data. Your cached data will update automatically when you are back online.',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.signal_wifi_off, color: AppColors.accentCyan, size: 48),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
