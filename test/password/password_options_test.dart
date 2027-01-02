import 'package:flutter_test/flutter_test.dart';
import 'package:fake_generator/password/data/password_charset.dart';
import 'package:fake_generator/password/data/password_options.dart';

void main() {
  group('PasswordCharset.symbols', () {
    test('offers every printable ASCII punctuation character once', () {
      final catalog = PasswordCharset.symbols.chars;
      final punctuation = [
        for (var code = 0x21; code < 0x7f; code++) String.fromCharCode(code),
      ].where((c) => !RegExp('[A-Za-z0-9]').hasMatch(c));

      expect(catalog.split('').toSet(), punctuation.toSet());
      expect(catalog, hasLength(punctuation.length));
    });
  });

  group('PasswordOptions', () {
    test('defaults to 16 characters with every class enabled, and no special '
        'character selected', () {
      const options = PasswordOptions();

      expect(options.length, 16);
      expect(options.charsets, PasswordCharset.values.toSet());
      expect(options.symbols, isEmpty);
      expect(options.pools, [
        PasswordCharset.uppercase.chars,
        PasswordCharset.lowercase.chars,
        PasswordCharset.digits.chars,
      ]);
    });

    test('only the last enabled class cannot be disabled', () {
      const all = PasswordOptions();
      const digitsOnly = PasswordOptions(charsets: {PasswordCharset.digits});

      expect(PasswordCharset.values.every(all.canDisable), isTrue);
      expect(digitsOnly.canDisable(PasswordCharset.digits), isFalse);
      expect(digitsOnly.canDisable(PasswordCharset.uppercase), isTrue);
    });

    test('special characters do not count as a class left while none is '
        'selected', () {
      const none = PasswordOptions(
        charsets: {PasswordCharset.digits, PasswordCharset.symbols},
      );

      expect(none.canDisable(PasswordCharset.digits), isFalse);
      expect(none.canDisable(PasswordCharset.symbols), isTrue);
      expect(
        none.withSymbol('#', true).canDisable(PasswordCharset.digits),
        isTrue,
      );
    });

    test('the last symbol can be deselected unless there is nothing else', () {
      const mixed = PasswordOptions(symbols: '#');
      const symbolsOnly = PasswordOptions(
        charsets: {PasswordCharset.symbols},
        symbols: '#',
      );

      expect(mixed.canDeselect('#'), isTrue);
      expect(mixed.canClearSymbols, isTrue);
      expect(symbolsOnly.canDeselect('#'), isFalse);
      expect(symbolsOnly.canDeselect('!'), isTrue);
      expect(symbolsOnly.canClearSymbols, isFalse);
      expect(symbolsOnly.withSymbol('!', true).canDeselect('#'), isTrue);
      expect(symbolsOnly.withSymbol('!', true).canClearSymbols, isFalse);
      expect(const PasswordOptions().canClearSymbols, isFalse);
    });

    test('keeps the selected symbols in catalog order, without repeats', () {
      const options = PasswordOptions(symbols: '#');

      expect(options.withSymbol('!', true).symbols, '!#');
      expect(options.withSymbol('#', true).symbols, '#');
      expect(options.withSymbol('!', true).withSymbol('#', false).symbols, '!');
    });

    test('compares charsets regardless of the order they were enabled', () {
      const a = PasswordOptions(
        charsets: {PasswordCharset.digits, PasswordCharset.lowercase},
      );
      const b = PasswordOptions(
        charsets: {PasswordCharset.lowercase, PasswordCharset.digits},
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(
        a.withCharset(PasswordCharset.digits, false),
        const PasswordOptions(charsets: {PasswordCharset.lowercase}),
      );
    });
  });
}
