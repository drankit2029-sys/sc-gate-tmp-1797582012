import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/core/question/expression.dart';

void main() {
  num run(String source, [Map<String, num> vars = const {}]) =>
      evalExpression(source, vars);

  test('arithmetic precedence and parentheses', () {
    expect(run('2 + 3 * 4'), 14);
    expect(run('(2 + 3) * 4'), 20);
    expect(run('10 / 4'), 2.5);
    expect(run('2 ^ 3 ^ 2'), closeTo(512, 1e-9)); // right-associative
    expect(run('-3 + 5'), 2);
    expect(run('2 * -3'), -6);
  });

  test('variables and constants', () {
    expect(run('u * t', {'u': 10, 't': 3}), 30);
    expect(run('pi'), closeTo(3.14159265, 1e-6));
    expect(run('sin(pi / 2)'), closeTo(1, 1e-9));
    expect(run('theta * pi / 180', {'theta': 180}), closeTo(3.14159265, 1e-6));
  });

  test('functions', () {
    expect(run('sqrt(16)'), 4);
    expect(run('abs(-7)'), 7);
    expect(run('round(9.6)'), 10);
    expect(run('floor(9.9)'), 9);
    expect(run('ceil(9.1)'), 10);
    expect(run('min(3, 5) + max(3, 5)'), 8);
    expect(run('log(1000)'), closeTo(3, 1e-9));
    expect(run('pow(2, 10)'), 1024);
  });

  test('comparisons evaluate to 1 or 0 for constraints', () {
    expect(run('u > 5', {'u': 10}), 1);
    expect(run('u > 5', {'u': 2}), 0);
    expect(run('u >= 10', {'u': 10}), 1);
    expect(run('u == 3', {'u': 3}), 1);
    expect(run('u != 3', {'u': 3}), 0);
    expect(run('u <= 2', {'u': 5}), 0);
  });

  test('malformed input and unknowns throw FormatException', () {
    expect(() => run('1 +'), throwsFormatException);
    expect(() => run('(1 + 2'), throwsFormatException);
    expect(() => run('nope + 1'), throwsFormatException);
    expect(() => run('mystery(2)'), throwsFormatException);
    expect(() => run('1 / 0'), throwsFormatException);
    expect(() => run('sqrt(-1)'), throwsFormatException);
    expect(() => run('1 2'), throwsFormatException);
  });
}
