import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../main.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';

class DenominationInput extends ConsumerStatefulWidget {
  final int denomination;
  final bool isNote;

  const DenominationInput({
    super.key,
    required this.denomination,
    required this.isNote,
  });

  @override
  ConsumerState<DenominationInput> createState() => _DenominationInputState();
}

class _DenominationInputState extends ConsumerState<DenominationInput>
    with TickerProviderStateMixin {
  late TextEditingController _controller;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _updateCount(int newCount) {
    // Update the denomination count
    final currentCounts = ref.read(denominationCountsProvider);
    final updatedCounts = Map<int, int>.from(currentCounts);
    updatedCounts[widget.denomination] = newCount;
    ref.read(denominationCountsProvider.notifier).state = updatedCounts;

    // Calculate and update total
    double total = 0;
    updatedCounts.forEach((denom, count) {
      total += denom * count;
    });
    ref.read(totalCashProvider.notifier).state = total;

    // Trigger pulse animation for visual feedback
    if (newCount > 0) {
      _pulseController.forward().then((_) => _pulseController.reverse());
      HapticFeedback.lightImpact();
    }
  }

  void _incrementCount() {
    final currentCount = int.tryParse(_controller.text) ?? 0;
    if (currentCount < 999999) {
      // Max limit
      final newCount = currentCount + 1;
      _controller.text = newCount.toString();
      _updateCount(newCount);
    }
  }

  void _decrementCount() {
    final currentCount = int.tryParse(_controller.text) ?? 0;
    if (currentCount > 0) {
      final newCount = currentCount - 1;
      _controller.text = newCount == 0 ? '' : newCount.toString();
      _updateCount(newCount);
    }
  }

  Color get _denominationColor {
    return AppConstants.denominationColors[widget.denomination] ??
        AppConstants.primaryGreen;
  }

  @override
  Widget build(BuildContext context) {
    final count =
        ref.watch(denominationCountsProvider)[widget.denomination] ?? 0;
    final totalValue = widget.denomination * count;

    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(
            color: count > 0
                ? _denominationColor.withOpacity(0.3)
                : Colors.grey.shade200,
            width: count > 0 ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (count > 0 ? _denominationColor : Colors.black)
                  .withOpacity(0.05),
              blurRadius: count > 0 ? 8 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Denomination Display
            Container(
              width: 80,
              height: 50,
              decoration: BoxDecoration(
                color: _denominationColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: _denominationColor.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '₹${widget.denomination}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.isNote ? 'NOTE' : 'COIN',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Input Section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Decrement Button
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: count > 0
                              ? Colors.red.shade100
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: IconButton(
                          onPressed: count > 0 ? _decrementCount : null,
                          icon: Icon(
                            Icons.remove,
                            color: count > 0
                                ? Colors.red.shade600
                                : Colors.grey.shade400,
                            size: 18,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Input Field
                      Expanded(
                        child: TextFormField(
                          controller: _controller,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6), // Max 999999
                          ],
                          decoration: InputDecoration(
                            hintText: '0',
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: _denominationColor),
                            ),
                          ),
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                          onChanged: (value) {
                            final newCount = int.tryParse(value) ?? 0;
                            if (newCount <= 999999) {
                              _updateCount(newCount);
                            }
                          },
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Increment Button
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppConstants.primaryGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: IconButton(
                          onPressed: count < 999999 ? _incrementCount : null,
                          icon: Icon(
                            Icons.add,
                            color: count < 999999
                                ? AppConstants.primaryGreen
                                : Colors.grey.shade400,
                            size: 18,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),

                  // Value Display
                  if (count > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            CurrencyFormatter.formatDenominationCount(
                                count, widget.denomination),
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                          ),
                          Text(
                            CurrencyFormatter.formatCompactCurrency(
                                totalValue.toDouble()),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: _denominationColor,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn()
                        .slide(begin: const Offset(0, 0.2), end: Offset.zero),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
