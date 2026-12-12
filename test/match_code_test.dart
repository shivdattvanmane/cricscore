/// CricScore Production — Match Code Generator Tests

import 'package:flutter_test/flutter_test.dart';
import 'package:cricscore/core/utils/match_code_generator.dart';

void main() {
  group('generateMatchCode', () {
    test('generates a 6-digit code', () {
      clearGeneratedCodes();
      final code = generateMatchCode();
      expect(code.length, 6);
      expect(int.tryParse(code), isNotNull);
    });

    test('generates unique codes', () {
      clearGeneratedCodes();
      final codes = <String>{};
      for (int i = 0; i < 100; i++) {
        codes.add(generateMatchCode());
      }
      expect(codes.length, 100);
    });

    test('does not repeat codes within same session', () {
      clearGeneratedCodes();
      final code1 = generateMatchCode();
      final code2 = generateMatchCode();
      expect(code1, isNot(equals(code2)));
    });
  });
}
