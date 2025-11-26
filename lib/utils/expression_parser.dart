import 'dart:math' as math;
import 'package:math_expressions/math_expressions.dart';

class ExpressionEvaluator {
  /// Evaluate expression string for scientific/basic mode.
  /// angleMode: 'deg' or 'rad'
  static double evaluate(String expr, {String angleMode = 'deg'}) {
    String s = expr;

    // Replace constants
    s = s.replaceAll('π', 'pi').replaceAll('PI', 'pi');
    s = s.replaceAll('e', math.e.toString());

    // ⭐ Fix: Replace × and ÷ with valid operators
    s = s.replaceAll('×', '*');
    s = s.replaceAll('÷', '/');

    // Implicit multiplication: 2pi -> 2*pi ; )(
    s = s.replaceAllMapped(RegExp(r'(\d)(pi|\()'), (m) => '${m[1]}*${m[2]}');
    s = s.replaceAllMapped(RegExp(r'(\))\s*\('), (m) => ')*(');

    // Degrees → convert trig arguments
    if (angleMode == 'deg') {
      s = s.replaceAllMapped(
        RegExp(r'(sin|cos|tan)\s*\(([^)]+)\)'),
            (m) {
          final fn = m.group(1);
          final inner = m.group(2);
          return '$fn(($inner)*pi/180)'; // convert deg → rad
        },
      );
    }

    Parser p = Parser();
    Expression exp = p.parse(s);

    // ⭐ IMPORTANT: bind variables
    ContextModel cm = ContextModel()
      ..bindVariable(Variable('pi'), Number(math.pi))
      ..bindVariable(Variable('e'), Number(math.e));

    final res = exp.evaluate(EvaluationType.REAL, cm);
    if (res is num) return res.toDouble();
    throw Exception('Evaluation error');
  }
}
