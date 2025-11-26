import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'constants.dart';
import 'providers/calculator_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/calculator_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AdvancedCalculatorApp());
}

class AdvancedCalculatorApp extends StatelessWidget {
  const AdvancedCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(builder: (context, themeProv, _) {
        return MaterialApp(
          title: 'Advanced Calculator',
          themeMode: themeProv.themeMode,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: kLightPrimary,
            colorScheme: ColorScheme.fromSwatch(brightness: Brightness.light).copyWith(secondary: kLightAccent),
            cardColor: Colors.white,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: kDarkPrimary,
            colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark).copyWith(secondary: kDarkAccent),
            cardColor: const Color(0xFF1F1F1F),
          ),
          routes: {
            '/': (_) => const CalculatorScreen(),
            '/history': (_) => const HistoryScreen(),
            '/settings': (_) => const SettingsScreen(),
          },
        );
      }),
    );
  }
}
