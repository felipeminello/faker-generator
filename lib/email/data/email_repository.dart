import 'dart:math';

import '../../name/data/name_gender.dart';
import '../../name/data/name_repository.dart';
import 'email_domain.dart';
import 'email_model.dart';

/// Generates email addresses the way Brazilians usually write theirs: a
/// first and a family name drawn by [NameRepository], without accents, in a
/// few arrangements (`joao.silva`, `silva.joao`, `jsilva`), some with a
/// number at the end.
///
/// They are drawn at random, not looked up anywhere, so one at a real
/// provider ([EmailDomain.providers]) may well be someone's.
class EmailRepository {
  EmailRepository({Random? random}) : this._(random ?? Random.secure());

  EmailRepository._(this._random) : _names = NameRepository(random: _random);

  final Random _random;
  final NameRepository _names;

  /// Largest batch [generateMany] makes.
  static const maxCount = 1000;

  /// Shortest and longest local part, the limits of a Gmail address.
  static const minLocalLength = 6, maxLocalLength = 30;

  /// How often an address has a number at the end of its local part.
  static const numberChance = 0.4;

  static const _particles = {'da', 'das', 'de', 'do', 'dos'};

  static const _unaccented = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', //
    'é': 'e', 'ê': 'e', 'í': 'i',
    'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ú': 'u', 'ü': 'u', 'ç': 'c',
  };

  /// [name] as it goes in an address: lowercase, without accents, spaces or
  /// particles (`Maria das Graças` is `mariagracas`).
  static String plain(String name) => name
      .toLowerCase()
      .split(' ')
      .where((word) => !_particles.contains(word))
      .expand((word) => word.split(''))
      .map((letter) => _unaccented[letter] ?? letter)
      .join();

  /// Returns a freshly generated address at one of the domains of [domain].
  EmailModel generate(EmailDomain domain) {
    String local;
    do {
      local = _localPart(_pick(domain.separators));
    } while (local.length < minLocalLength || local.length > maxLocalLength);
    return EmailModel(local, _pick(domain.domains));
  }

  /// Returns [count] distinct addresses (see [generate]).
  List<EmailModel> generateMany(int count, EmailDomain domain) {
    final emails = <EmailModel>{};
    while (emails.length < count) {
      emails.add(generate(domain));
    }
    return emails.toList();
  }

  String _localPart(String separator) {
    final name = _names.generate(_pick(NameGender.values));
    final first = plain(name.firstName);
    final last = plain(name.surnames.last);
    // First name first, the most common arrangement, half of the time.
    final names = switch (_random.nextInt(4)) {
      0 => '${first[0]}$last',
      1 => '$last$separator$first',
      _ => '$first$separator$last',
    };
    return _random.nextDouble() < numberChance ? '$names${_number()}' : names;
  }

  /// A year of birth, 1960 to 2005, or a number from 1 to 99.
  int _number() =>
      _random.nextBool() ? 1960 + _random.nextInt(46) : 1 + _random.nextInt(99);

  T _pick<T>(List<T> values) => values[_random.nextInt(values.length)];
}
