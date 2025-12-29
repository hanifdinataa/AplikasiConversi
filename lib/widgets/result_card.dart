// lib/widgets/result_card.dart

import 'package:flutter/material.dart';
import '../utils/formatter.dart';

class ResultCard extends StatelessWidget {
  final double amount;
  final String fromCurrency;
  final double result;
  final String toCurrency;

  const ResultCard({
    Key? key,
    required this.amount,
    required this.fromCurrency,
    required this.result,
    required this.toCurrency,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "${Formatter.formatNumber(amount)} $fromCurrency",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Icon(Icons.arrow_downward, size: 28, color: Colors.blue),
            const SizedBox(height: 8),
            Text(
              "${Formatter.formatNumber(result)} $toCurrency",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
