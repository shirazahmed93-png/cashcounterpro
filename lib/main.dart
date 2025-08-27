import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: CashCounterProApp()));
}

class CashCounterProApp extends StatelessWidget {
  const CashCounterProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cash Counter Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, primarySwatch: Colors.green),
      home: Scaffold(
        appBar: AppBar(title: Text('Cash Counter Pro')),
        body:
            Center(child: Text('Home Loaded', style: TextStyle(fontSize: 24))),
      ),
    );
  }
}
