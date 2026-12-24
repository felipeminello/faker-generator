import 'dart:math';

import '../../cpf/data/uf.dart';
import 'area_codes.dart';
import 'phone_kind.dart';
import 'phone_model.dart';

/// Generates Brazilian phone numbers that follow Anatel's numbering plan: an
/// area code in use, then a mobile or a landline number.
///
/// Brazil sets no range aside for fictitious numbers, and these are drawn at
/// random, not looked up anywhere, so one may well be a real line.
class PhoneRepository {
  PhoneRepository({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  /// Largest batch [generateMany] makes.
  static const maxCount = 1000;

  /// Returns a freshly generated number of [kind] with one of the area codes
  /// of [uf], or any of them when it is `null`. Every code is equally likely.
  PhoneModel generate(PhoneKind kind, {Uf? uf}) {
    final areaCodes = AreaCodes.of(uf);
    return PhoneModel(
      areaCodes[_random.nextInt(areaCodes.length)],
      '${_prefix(kind)}${'${_random.nextInt(10000000)}'.padLeft(7, '0')}',
    );
  }

  /// Returns [count] distinct numbers of [kind] and [uf] (see [generate]).
  List<PhoneModel> generateMany(int count, PhoneKind kind, {Uf? uf}) {
    final phones = <PhoneModel>{};
    while (phones.length < count) {
      phones.add(generate(kind, uf: uf));
    }
    return phones.toList();
  }

  /// What comes before the last seven digits. Mobile numbers get the ninth
  /// digit and then 6 to 9, the range they had before it was added, which
  /// even the strictest validators accept.
  String _prefix(PhoneKind kind) => switch (kind) {
    PhoneKind.mobile => '9${6 + _random.nextInt(4)}',
    PhoneKind.landline => '${2 + _random.nextInt(4)}',
  };
}
