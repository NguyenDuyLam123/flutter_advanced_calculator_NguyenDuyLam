import 'package:flutter_test/flutter_test.dart';
import 'package:calculator_app/providers/calculator_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();  // Thêm dòng này

  test('programmer AND/OR/XOR shifts', () {
    final p = CalculatorProvider();

    final res1 = p.testEvalProgrammer('0xFF & 0x0F', 16);
    expect(res1, 0x0F);

    final res2 = p.testEvalProgrammer('0x01 << 4', 16);
    expect(res2, 0x10);
  });
}
