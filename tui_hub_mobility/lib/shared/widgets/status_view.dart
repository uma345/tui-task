// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class StatusView extends StatelessWidget {
  const StatusView({required this.message, this.icon, this.action, super.key});

  final String message;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (icon case final symbol?)
              Icon(symbol, size: 32, color: colors.primary)
            else
              const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(message, textAlign: TextAlign.center),
            ),
            if (action case final button?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(child: button),
              ),
          ],
        ),
      ),
    );
  }
}
