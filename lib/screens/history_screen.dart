import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<CalculatorProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(onPressed: prov.clearHistory, icon: const Icon(Icons.delete))
        ],
      ),
      body: prov.history.isEmpty
          ? const Center(child: Text('No history yet'))
          : ListView.builder(
        itemCount: prov.history.length,
        itemBuilder: (context, i) {
          final item = prov.history[i];
          return Dismissible(
            key: Key(item + i.toString()),
            onDismissed: (_) => prov.removeHistoryAt(i),
            background: Container(color: Colors.red),
            child: ListTile(
              title: Text(item),
              onTap: () {
                // try to reuse result (after =)
                final parts = item.split('=');
                if (parts.length >= 2) {
                  final res = parts.last.trim();
                  prov.display = res;
                  prov.expression = '';
                  Navigator.of(context).pop();
                }
              },
            ),
          );
        },
      ),
    );
  }
}
