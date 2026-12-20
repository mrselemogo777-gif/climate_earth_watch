import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../design/tokens/colors.dart';
import 'offline_message.dart';

class OfflineAwareScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Color? backgroundColor;

  const OfflineAwareScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ConnectivityResult>>(
      future: Connectivity().checkConnectivity(),
      builder: (context, snapshot) {
        final isOffline = snapshot.hasData && snapshot.data!.every((r) => r == ConnectivityResult.none);
        return Scaffold(
          backgroundColor: backgroundColor ?? AppColors.primaryDeep,
          appBar: appBar,
          body: isOffline ? const OfflineMessage() : body,
        );
      },
    );
  }
}
