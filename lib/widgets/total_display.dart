import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import 'animated_counter.dart';

class TotalDisplay extends StatelessWidget {
  final double total;

  const TotalDisplay({
    super.key,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppConstants.primaryGreen,
            AppConstants.lightGreen,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryGreen.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Title
          Text(
            'Total Amount',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
          ),

          const SizedBox(height: 8),

          // Animated Total
          AnimatedCounter(
            value: total,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 36,
                ),
          ),

          const SizedBox(height: 8),

          // Amount in Words (for significant amounts)
          if (total > 0)
            Text(
              CurrencyFormatter.formatAmountInWords(total),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 16),

          // Stats Row
          if (total > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  'Compact',
                  CurrencyFormatter.formatCompactCurrency(total),
                  Icons.compress,
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.white30,
                ),
                _buildStatItem(
                  context,
                  'Large Amount',
                  total >= AppConstants.confettiThreshold ? '🎉' : '💰',
                  null,
                ),
              ],
            )
                .animate()
                .fadeIn(delay: 500.ms)
                .slide(begin: const Offset(0, 0.2)),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      BuildContext context, String label, String value, IconData? icon) {
    return Column(
      children: [
        if (icon != null)
          Icon(icon, color: Colors.white70, size: 16)
        else
          Text(value, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white60,
                fontSize: 10,
              ),
        ),
        if (icon != null)
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
      ],
    );
  }
}
