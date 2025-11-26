import 'dart:math';
import 'package:flutter/material.dart';
import '../models/calculator_mode.dart';
import '../services/storage_service.dart';
import '../utils/expression_parser.dart';

class CalculatorProvider extends ChangeNotifier {
  // Display & expression
  String display = '0';
  String expression = '';
  double? lastResult;

  // Settings
  CalculatorMode mode = CalculatorMode.basic;
  String angleMode = 'deg'; // 'deg' or 'rad'
  int precision = 6;
  int historySize = 50;

  // Memory
  String memory = '0';

  // History (most recent first)
  List<String> history = [];

  // Programmer state: current base
  int programmerBase = 10; // 2,8,10,16
  // When in programmer mode, we keep an int accumulator
  int programmerValue = 0;

  CalculatorProvider() {
    _loadAll();
  }

  Future<void> _loadAll() async {
    history = await StorageService.loadHistory();
    angleMode = await StorageService.loadAngleMode();
    precision = await StorageService.loadPrecision();
    memory = await StorageService.loadMemory();
    historySize = await StorageService.loadHistorySize();
    final savedMode = await StorageService.loadMode();
    if (savedMode == 'scientific') mode = CalculatorMode.scientific;
    else if (savedMode == 'programmer') mode = CalculatorMode.programmer;
    else mode = CalculatorMode.basic;
    notifyListeners();
  }

  // MODE
  void setMode(CalculatorMode m) {
    mode = m;
    StorageService.saveMode(m == CalculatorMode.basic ? 'basic' : m == CalculatorMode.scientific ? 'scientific' : 'programmer');
    // reset some states accordingly
    if (m == CalculatorMode.programmer) {
      // convert display to programmerValue
      programmerValue = _parseDisplayToInt(display, programmerBase);
      display = _formatProgrammer(programmerValue, programmerBase);
    }
    notifyListeners();
  }

  // INPUT / EDITING
  void input(String v) {
    if (display == 'Error') display = '0';
    if (mode == CalculatorMode.programmer) {
      // accept only valid digits for current base
      if (_isValidProgrammerInput(v)) {
        if (display == '0') display = v;
        else display += v;
        programmerValue = _parseDisplayToInt(display, programmerBase);
      }
    } else {
      // scientific/basic: append
      if (display == '0' && v != '.') display = v;
      else display += v;
    }
    notifyListeners();
  }

  void clear() {
    display = '0';
    expression = '';
    notifyListeners();
  }

  void backspace() {
    if (display == 'Error') {
      display = '0';
      notifyListeners();
      return;
    }
    if (display.length <= 1) display = '0';
    else display = display.substring(0, display.length - 1);
    if (mode == CalculatorMode.programmer) {
      programmerValue = _parseDisplayToInt(display, programmerBase);
    }
    notifyListeners();
  }

  void appendOperator(String op) {
    if (mode == CalculatorMode.programmer) {
      // evaluate current programmerValue with previous expression if needed
      // We'll treat appendOperator as building an expression string (e.g., "0xFF & 0x0F")
      expression += '${_formatProgrammer(programmerValue, programmerBase)} $op ';
      display = '0';
      programmerValue = 0;
    } else {
      expression += display + op;
      display = '0';
    }
    notifyListeners();
  }

  // EVALUATE
  void evaluate() {
    if (mode == CalculatorMode.programmer) {
      // finalize expression
      String expr = expression;
      if (expr.isEmpty) {
        // nothing to compute, just show current programmerValue
        display = _formatProgrammer(programmerValue, programmerBase);
        notifyListeners();
        return;
      } else {
        expr += _formatProgrammer(programmerValue, programmerBase);
      }
      try {
        final res = _evaluateProgrammerExpression(expr, programmerBase);
        programmerValue = res;
        display = _formatProgrammer(res, programmerBase);
        _addHistory('$expr = ${display}');
        expression = '';
        notifyListeners();
      } catch (e) {
        display = 'Error';
        notifyListeners();
      }
      return;
    }

    // Basic / Scientific
    String toEval = expression.isEmpty ? display : expression + display;
    try {
      final res = ExpressionEvaluator.evaluate(toEval, angleMode: angleMode);
      lastResult = res;
      display = _formatResult(res);
      _addHistory('$toEval = $display');
      expression = '';
    } catch (e) {
      display = 'Error';
    }
    notifyListeners();
  }

  // MEMORY OPERATIONS
  void memoryPlus() {
    final cur = double.tryParse(memory) ?? 0.0;
    final add = double.tryParse(display) ?? 0.0;
    memory = (cur + add).toString();
    StorageService.saveMemory(memory);
    notifyListeners();
  }

  void memoryMinus() {
    final cur = double.tryParse(memory) ?? 0.0;
    final sub = double.tryParse(display) ?? 0.0;
    memory = (cur - sub).toString();
    StorageService.saveMemory(memory);
    notifyListeners();
  }

  void memoryRecall() {
    display = memory;
    notifyListeners();
  }

  void memoryClear() {
    memory = '0';
    StorageService.saveMemory(memory);
    notifyListeners();
  }

  // SETTINGS
  Future<void> setAngleMode(String v) async {
    angleMode = v;
    await StorageService.saveAngleMode(v);
    notifyListeners();
  }
  Future<void> setPrecision(int p) async {
    precision = p;
    await StorageService.savePrecision(p);
    notifyListeners();
  }
  Future<void> setHistorySize(int n) async {
    historySize = n;
    await StorageService.saveHistorySize(n);
    // Trim history if needed
    if (history.length > historySize) {
      history = history.sublist(0, historySize);
      await StorageService.saveHistory(history);
    }
    notifyListeners();
  }

  // HISTORY
  void _addHistory(String item) {
    history.insert(0, item);
    if (history.length > historySize) history = history.sublist(0, historySize);
    StorageService.saveHistory(history);
  }
  Future<void> clearHistory() async {
    history.clear();
    await StorageService.saveHistory(history);
    notifyListeners();
  }
  Future<void> removeHistoryAt(int idx) async {
    if (idx >= 0 && idx < history.length) {
      history.removeAt(idx);
      await StorageService.saveHistory(history);
      notifyListeners();
    }
  }

  // UTIL format/result
  String _formatResult(double val) {
    if (val.isInfinite || val.isNaN) return 'Error';
    // use precision
    final str = val.toStringAsFixed(precision);
    // trim trailing zeros
    return str.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  // -------------------- Programmer helpers --------------------
  bool _isValidProgrammerInput(String v) {
    final set = programmerBase == 2
        ? RegExp(r'^[01]$')
        : programmerBase == 8
        ? RegExp(r'^[0-7]$')
        : programmerBase == 10
        ? RegExp(r'^[0-9]$')
        : RegExp(r'^[0-9A-Fa-f]$');
    return set.hasMatch(v);
  }

  int _parseDisplayToInt(String s, int base) {
    try {
      // remove prefixes
      final cleaned = s.replaceAll(RegExp(r'0x|0X'), '').trim();
      return int.parse(cleaned, radix: base);
    } catch (_) {
      return 0;
    }
  }

  String _formatProgrammer(int value, int base) {
    if (base == 2) return value.toRadixString(2).toUpperCase();
    if (base == 8) return value.toRadixString(8).toUpperCase();
    if (base == 16) return '0x' + value.toRadixString(16).toUpperCase();
    return value.toString();
  }

  void setProgrammerBase(int base) {
    if (![2,8,10,16].contains(base)) return;
    programmerBase = base;
    // convert current value and display
    programmerValue = _parseDisplayToInt(display, programmerBase);
    display = _formatProgrammer(programmerValue, programmerBase);
    notifyListeners();
  }

  // Public wrapper for unit testing programmer evaluator
  int testEvalProgrammer(String expr, int base) {
    return _evaluateProgrammerExpression(expr, base);
  }
  // Evaluate programmer expression containing hex/dec numbers and operators &,|,^,~,<<,>>
  int _evaluateProgrammerExpression(String expr, int base) {
    // Very small parser: replace hex/0x.. with decimal int, then eval left to right with operator precedence for shifts and bitwise
    // For safety, we implement a simple tokenizer and evaluator supporting: AND ('AND' or '&'), OR('OR' or '|'), XOR('XOR' or '^'), NOT('NOT' or '~'), <<, >>
    // Tokens separated by spaces in our expression building (we used spaces when appending operators)
    final tokens = expr.split(' ').where((t) => t.isNotEmpty).toList();

    // convert number tokens
    List<dynamic> tkns = tokens.map((t) {
      final low = t.toLowerCase();
      if (low == 'and' || low == '&' || low == 'or' || low == '|' || low == 'xor' || low == '^' || low == 'not' || low == '~' || low == '<<' || low == '>>' || low == '(' || low == ')') {
        return low;
      } else {
        // parse number in its prefix
        String num = t;
        if (num.startsWith('0x') || num.startsWith('0X')) {
          return int.parse(num.substring(2), radix: 16);
        }
        // try base-based parse
        try {
          return int.parse(num, radix: base);
        } catch (_) {
          // fallback decimal
          return int.parse(num);
        }
      }
    }).toList();

    // Convert unary NOT first: implement by scanning and applying to next number or parenthesized expression (simple)
    // For simplicity: we will not support parentheses complex nested in this small evaluator; assume linear token sequence.
    // We'll process NOT by converting sequences: 'not', n -> (~n)
    List<dynamic> step1 = [];
    for (int i=0;i<tkns.length;i++) {
      final token = tkns[i];
      if (token == 'not' || token == '~') {
        final next = (i+1 < tkns.length) ? tkns[i+1] : 0;
        if (next is int) {
          step1.add(~next);
          i++; // skip next
        } else {
          // unsupported: push 0
          step1.add(0);
        }
      } else {
        step1.add(token);
      }
    }

    // process shifts first (<<, >>)
    List<dynamic> step2 = [];
    int idx = 0;
    while (idx < step1.length) {
      final tk = step1[idx];
      if (tk == '<<' || tk == '>>') {
        // apply to previous number and next number
        final prev = step2.removeLast();
        final next = (idx+1 < step1.length) ? step1[idx+1] : 0;
        int res;
        if (tk == '<<') res = (prev as int) << (next as int);
        else res = (prev as int) >> (next as int);
        step2.add(res);
        idx += 2;
      } else {
        step2.add(tk);
        idx++;
      }
    }

    // process &, ^, | left-to-right
    int acc = (step2[0] is int) ? step2[0] as int : 0;
    idx = 1;
    while (idx < step2.length) {
      final op = step2[idx];
      final right = (idx+1 < step2.length && step2[idx+1] is int) ? step2[idx+1] as int : 0;
      if (op == 'and' || op == '&') acc = acc & right;
      else if (op == 'xor' || op == '^') acc = acc ^ right;
      else if (op == 'or' || op == '|') acc = acc | right;
      else {
        // unknown token - skip
      }
      idx += 2;
    }

    return acc;
  }
}
