import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../widgets/display_area.dart';
import '../widgets/button_grid.dart';
import '../constants.dart';
import '../models/calculator_mode.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<CalculatorProvider>(context);

    final basicRows = [
      ['C', 'CE', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '-'],
      ['1', '2', '3', '+'],
      ['±', '0', '.', '='],
    ];

    final scientificRows = [
      ['2nd', 'sin', 'cos', 'tan', 'ln', 'log'],
      ['x²', '√', 'x^y', '(', ')', '÷'],
      ['MC', '7', '8', '9', 'C', '×'],
      ['MR', '4', '5', '6', 'CE', '-'],
      ['M+', '1', '2', '3', '%', '+'],
      ['M-', '±', '0', '.', 'π', '='],
    ];

    final programmerRows = [
      ['BIN', 'OCT', 'DEC', 'HEX'],
      ['AND', 'OR', 'XOR', 'NOT'],
      ['<<', '>>', '(', ')'],
      ['7', '8', '9', '÷'],
      ['4', '5', '6', '×'],
      ['1', '2', '3', '-'],
      ['0', 'A', 'B', '+'],
      ['C', 'D', 'E', 'F'],
    ];

    void handle(String v) {
      switch (v) {
        case 'C':
          prov.clear();
          break;
        case 'CE':
          prov.backspace();
          break;
        case '=':
          prov.evaluate();
          break;
        case 'MC':
          prov.memoryClear();
          break;
        case 'MR':
          prov.memoryRecall();
          break;
        case 'M+':
          prov.memoryPlus();
          break;
        case 'M-':
          prov.memoryMinus();
          break;
      // programmer controls
        case 'BIN':
          prov.setProgrammerBase(2); prov.setMode(CalculatorMode.programmer);
          break;
        case 'OCT':
          prov.setProgrammerBase(8); prov.setMode(CalculatorMode.programmer);
          break;
        case 'DEC':
          prov.setProgrammerBase(10); prov.setMode(CalculatorMode.programmer);
          break;
        case 'HEX':
          prov.setProgrammerBase(16); prov.setMode(CalculatorMode.programmer);
          break;
        case 'AND':
        case 'OR':
        case 'XOR':
        case 'NOT':
        case '<<':
        case '>>':
          prov.appendOperator(v.toLowerCase());
          break;
        default:
        // scientific/basic parsing
          if (['+', '-', '×', '÷', '%', '^'].contains(v)) {
            prov.appendOperator(v);
          } else if (v == 'π') {
            prov.input('pi');
          } else if (v == 'x²') {
            prov.input('^2');
          } else if (v == '√') {
            prov.input('sqrt(');
          } else if (v == 'x^y') {
            prov.input('^');
          } else if (v == 'sin' || v == 'cos' || v == 'tan' || v == 'ln' || v == 'log') {
            prov.input('$v(');
          } else {
            prov.input(v);
          }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Calculator'),
          actions: [
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: () => Navigator.of(context).pushNamed('/history'),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.of(context).pushNamed('/settings'),
            ),
            PopupMenuButton<CalculatorMode>(
              onSelected: (m) => prov.setMode(m),
              itemBuilder: (ctx) => [
                const PopupMenuItem(value: CalculatorMode.basic, child: Text('Basic')),
                const PopupMenuItem(value: CalculatorMode.scientific, child: Text('Scientific')),
                const PopupMenuItem(value: CalculatorMode.programmer, child: Text('Programmer')),
              ],
            ),
          ]
      ),
      body: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: DisplayArea(
                equation: prov.expression,
                display: prov.display,
                onSwipeDelete: () => prov.backspace(),
                onLongPressClear: () => prov.clearHistory(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              flex: 7,
              child: Builder(builder: (_) {
                switch (prov.mode) {
                  case CalculatorMode.basic:
                    return ButtonGrid(rows: basicRows, onPressed: handle);
                  case CalculatorMode.scientific:
                    return ButtonGrid(rows: scientificRows, onPressed: handle);
                  case CalculatorMode.programmer:
                    return ButtonGrid(rows: programmerRows, onPressed: handle);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}
