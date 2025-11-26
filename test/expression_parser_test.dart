import 'package:flutter_test/flutter_test.dart';
import 'package:calculator_app/utils/expression_parser.dart';
import 'dart:math' as math;

void main() {
  test('basic arithmetic', () {
    expect(ExpressionEvaluator.evaluate('2+3'), 5);
    expect(ExpressionEvaluator.evaluate('5-2'), 3);
    expect(ExpressionEvaluator.evaluate('4*2'), 8);
    expect(ExpressionEvaluator.evaluate('8/2'), 4);
  });

  test('trig degrees', () {
    final res = ExpressionEvaluator.evaluate('sin(90)', angleMode: 'deg');
    expect(res, closeTo(1.0, 1e-6));
  });

  test('constants and implicit multiply', () {
    final res = ExpressionEvaluator.evaluate('2*pi', angleMode: 'rad');
    expect(res, closeTo(2 * math.pi, 1e-9));
  });
}
