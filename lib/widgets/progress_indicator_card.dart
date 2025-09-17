import 'package:flutter/material.dart';

class ProgressIndicatorCard extends StatelessWidget {
  final String title;
  final double value; // e.g., 0.7 for 70%

  const ProgressIndicatorCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: value, minHeight: 8),
            const SizedBox(height: 4),
            Text('${(value * 100).toStringAsFixed(0)}% complete'),
          ],
        ),
      ),
    );
  }
}
