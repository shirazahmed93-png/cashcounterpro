import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Map of counts
  final Map<int, int> _counts = {2000: 0};
  double _total = 0;

  void _updateTotal() {
    _total = _counts.entries
        .map((e) => e.key * e.value)
        .fold(0, (sum, value) => sum + value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Total display
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.green.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Total: ₹${_total.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),

        // Single denomination row for ₹2000
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Text('₹2000', style: TextStyle(fontSize: 18)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: () {
                  if (_counts[2000]! > 0) {
                    _counts[2000] = _counts[2000]! - 1;
                    _updateTotal();
                  }
                },
              ),
              Text(
                '${_counts[2000]}',
                style: const TextStyle(fontSize: 18),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  _counts[2000] = _counts[2000]! + 1;
                  _updateTotal();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
