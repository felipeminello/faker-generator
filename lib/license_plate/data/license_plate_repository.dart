import 'dart:math';

import '../../cpf/data/uf.dart';
import 'license_plate_model.dart';
import 'plate_series.dart';

/// Generates plates from the letter series of a unit of the federation (or
/// of any of them). They are drawn at random, not looked up anywhere, so a
/// generated plate may well belong to a real vehicle.
class LicensePlateRepository {
  LicensePlateRepository({Random? random})
    : _random = random ?? Random.secure();

  final Random _random;

  /// Largest batch [generateMany] makes.
  static const maxCount = 1000;

  /// Returns a freshly generated plate of [uf], or of any unit when it is
  /// `null`.
  ///
  /// Every series [uf] was allocated is equally likely (so a long run is
  /// drawn more often than a short one), and the number is 0001 to 9999.
  LicensePlateModel generate({Uf? uf}) {
    final runs = PlateSeries.of(uf);
    var index = _random.nextInt(
      runs.fold(0, (total, series) => total + series.size),
    );
    for (final series in runs) {
      if (index < series.size) {
        return LicensePlateModel(series[index], 1 + _random.nextInt(9999));
      }
      index -= series.size;
    }
    throw StateError('No plate series for ${uf?.code}');
  }

  /// Returns [count] distinct plates of [uf] (see [generate]).
  List<LicensePlateModel> generateMany(int count, {Uf? uf}) {
    final plates = <LicensePlateModel>{};
    while (plates.length < count) {
      plates.add(generate(uf: uf));
    }
    return plates.toList();
  }
}
