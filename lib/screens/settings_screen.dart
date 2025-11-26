import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<CalculatorProvider>(context);
    final themeProv = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Angle Mode'),
            subtitle: Text('Current: ${prov.angleMode}'),
            trailing: DropdownButton<String>(
              value: prov.angleMode,
              items: const [
                DropdownMenuItem(value: 'deg', child: Text('Degrees')),
                DropdownMenuItem(value: 'rad', child: Text('Radians')),
              ],
              onChanged: (v) => prov.setAngleMode(v!),
            ),
          ),
          ListTile(
            title: const Text('Precision'),
            subtitle: Text('Decimal places: ${prov.precision}'),
            trailing: DropdownButton<int>(
                value: prov.precision,
                items: List.generate(9, (i) => i + 2).map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
                onChanged: (v) => prov.setPrecision(v!)),
          ),
          ListTile(
            title: const Text('History size'),
            subtitle: Text('Max saved calculations: ${prov.historySize}'),
            trailing: DropdownButton<int>(
                value: prov.historySize,
                items: const [25, 50, 100].map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
                onChanged: (v) => prov.setHistorySize(v!)),
          ),
          ListTile(
            title: const Text('Theme'),
            subtitle: Text('Current: ${themeProv.themeMode.name}'),
            trailing: DropdownButton<String>(
              value: themeProv.themeMode == ThemeMode.dark ? 'dark' : themeProv.themeMode == ThemeMode.light ? 'light' : 'system',
              items: const [
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
                DropdownMenuItem(value: 'system', child: Text('System')),
              ],
              onChanged: (v) {
                if (v == 'light') themeProv.setTheme(ThemeMode.light);
                else if (v == 'dark') themeProv.setTheme(ThemeMode.dark);
                else themeProv.setTheme(ThemeMode.system);
              },
            ),
          ),
          ListTile(
            title: const Text('Clear All History'),
            trailing: ElevatedButton(
              onPressed: prov.clearHistory,
              child: const Text('Clear'),
            ),
          ),
        ],
      ),
    );
  }
}
