/// A tiny, safe arithmetic expression evaluator for question templates.
///
/// Templates write the answer and distractor rules as expressions over their
/// generated parameters (`u*u*sin(2*theta*pi/180)/10`). This evaluator
/// supports numbers, the variables passed in, `+ - * / ^`, parentheses,
/// unary minus, commas for multi-argument functions, and a fixed set of math
/// functions. It never evaluates Dart code, so a template pack is data, not
/// an executable payload.
library;

import 'dart:math' as math;

/// Evaluates [source] with [variables] bound by name.
///
/// Throws [FormatException] with a readable message for unknown variables,
/// unknown functions, or malformed syntax.
num evalExpression(String source, Map<String, num> variables) {
  final parser = _Parser(source, variables);
  final value = parser.parseExpression();
  parser.expectEnd();
  if (value.isNaN || value.isInfinite) {
    throw FormatException(
      'expression "$source" did not evaluate to a '
      'finite number ($value)',
    );
  }
  return value;
}

const Map<String, num> _constants = <String, num>{'pi': math.pi, 'e': math.e};

/// Functions taking one argument.
final Map<String, num Function(num)> _unaryFunctions =
    <String, num Function(num)>{
      'sin': (x) => math.sin(x),
      'cos': (x) => math.cos(x),
      'tan': (x) => math.tan(x),
      'asin': (x) => math.asin(x),
      'acos': (x) => math.acos(x),
      'atan': (x) => math.atan(x),
      'sqrt': (x) => math.sqrt(x),
      'abs': (x) => x.abs(),
      'log': (x) => math.log(x) / math.ln10,
      'ln': (x) => math.log(x),
      'exp': (x) => math.exp(x),
      'round': (x) => x.roundToDouble(),
      'floor': (x) => x.floorToDouble(),
      'ceil': (x) => x.ceilToDouble(),
    };

class _Parser {
  _Parser(this.source, this.variables) : _chars = source.split(''), _index = 0;

  final String source;
  final Map<String, num> variables;
  final List<String> _chars;
  int _index;

  bool get _done => _index >= _chars.length;

  String get _peek => _chars[_index];

  void _skipSpaces() {
    while (!_done && _chars[_index] == ' ') {
      _index++;
    }
  }

  num parseExpression() => _parseComparison();

  /// One comparison at most (`a > b`, `a <= b`, `a == b`, ...); it evaluates
  /// to 1 or 0 so template constraints can be expressions without a boolean
  /// type. Constraints are combined by AND at the call site.
  num _parseComparison() {
    final left = _parseSum();
    _skipSpaces();
    if (_done) return left;
    final one = _peek;
    final two = _index + 1 < _chars.length ? _chars[_index + 1] : '';
    String? op;
    if (one == '>' || one == '<' || one == '=' || one == '!') {
      if (two == '=') {
        op = '$one$two';
      } else if (one == '>' || one == '<') {
        op = one;
      }
    }
    if (op == null) return left;
    _index += op.length;
    final right = _parseSum();
    return switch (op) {
      '>' => left > right ? 1 : 0,
      '<' => left < right ? 1 : 0,
      '>=' => left >= right ? 1 : 0,
      '<=' => left <= right ? 1 : 0,
      '==' => left == right ? 1 : 0,
      _ => left != right ? 1 : 0,
    };
  }

  void expectEnd() {
    _skipSpaces();
    if (!_done) {
      throw FormatException('unexpected "${_chars[_index]}" in "$source"');
    }
  }

  num _parseSum() {
    var value = _parseProduct();
    while (true) {
      _skipSpaces();
      if (_done) return value;
      final c = _peek;
      if (c == '+') {
        _index++;
        value += _parseProduct();
      } else if (c == '-') {
        _index++;
        value -= _parseProduct();
      } else {
        return value;
      }
    }
  }

  num _parseProduct() {
    var value = _parseUnary();
    while (true) {
      _skipSpaces();
      if (_done) return value;
      final c = _peek;
      if (c == '*') {
        _index++;
        value *= _parseUnary();
      } else if (c == '/') {
        _index++;
        final divisor = _parseUnary();
        if (divisor == 0) {
          throw FormatException('division by zero in "$source"');
        }
        value /= divisor;
      } else {
        return value;
      }
    }
  }

  num _parseUnary() {
    _skipSpaces();
    if (!_done && _peek == '-') {
      _index++;
      return -_parseUnary();
    }
    if (!_done && _peek == '+') {
      _index++;
      return _parseUnary();
    }
    return _parsePower();
  }

  num _parsePower() {
    final base = _parseAtom();
    _skipSpaces();
    if (!_done && _peek == '^') {
      _index++;
      // Right-associative, and the exponent may itself be signed.
      final exponent = _parseUnary();
      return math.pow(base, exponent);
    }
    return base;
  }

  num _parseAtom() {
    _skipSpaces();
    if (_done) throw FormatException('unexpected end of "$source"');
    final c = _peek;
    if (c == '(') {
      _index++;
      final value = _parseComparison();
      _skipSpaces();
      if (_done || _peek != ')') {
        throw FormatException('missing ")" in "$source"');
      }
      _index++;
      return value;
    }
    if (_isDigit(c) || c == '.') return _parseNumber();
    if (_isLetter(c)) return _parseName();
    throw FormatException('unexpected "$c" in "$source"');
  }

  num _parseNumber() {
    final start = _index;
    while (!_done && (_isDigit(_peek) || _peek == '.')) {
      _index++;
    }
    final text = source.substring(start, _index);
    final value = num.tryParse(text);
    if (value == null) throw FormatException('bad number "$text"');
    return value;
  }

  num _parseName() {
    final start = _index;
    while (!_done && (_isLetter(_peek) || _isDigit(_peek) || _peek == '_')) {
      _index++;
    }
    final name = source.substring(start, _index);
    _skipSpaces();
    if (!_done && _peek == '(') {
      _index++;
      final args = <num>[];
      _skipSpaces();
      if (!_done && _peek == ')') {
        _index++;
      } else {
        while (true) {
          args.add(_parseComparison());
          _skipSpaces();
          if (_done) throw FormatException('missing ")" after "$name("');
          if (_peek == ',') {
            _index++;
            continue;
          }
          if (_peek == ')') {
            _index++;
            break;
          }
          throw FormatException('unexpected "$_peek" in arguments of $name');
        }
      }
      return _callFunction(name, args);
    }
    if (variables.containsKey(name)) return variables[name]!;
    if (_constants.containsKey(name)) return _constants[name]!;
    throw FormatException('unknown variable "$name" in "$source"');
  }

  num _callFunction(String name, List<num> args) {
    if (name == 'min' && args.length == 2) return math.min(args[0], args[1]);
    if (name == 'max' && args.length == 2) return math.max(args[0], args[1]);
    if (name == 'pow' && args.length == 2) return math.pow(args[0], args[1]);
    final unary = _unaryFunctions[name];
    if (unary != null && args.length == 1) return unary(args[0]);
    throw FormatException('unknown function "$name" or wrong argument count');
  }

  static bool _isDigit(String c) =>
      c.compareTo('0') >= 0 && c.compareTo('9') <= 0;

  static bool _isLetter(String c) =>
      (c.compareTo('a') >= 0 && c.compareTo('z') <= 0) ||
      (c.compareTo('A') >= 0 && c.compareTo('Z') <= 0);
}
