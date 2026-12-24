import 'package:flutter/foundation.dart';

import 'phone_format.dart';

/// Immutable representation of a generated phone number: its area code and
/// the subscriber's number, which read the same in every [PhoneFormat].
@immutable
class PhoneModel {
  const PhoneModel(this.areaCode, this.subscriber)
    : assert(subscriber.length == 8 || subscriber.length == 9);

  /// Brazil's country code.
  static const countryCode = 55;

  /// The two-digit area code (DDD).
  final int areaCode;

  /// The bare digits after the area code: nine for a mobile phone
  /// (`987654321`), eight for a landline (`31234567`).
  final String subscriber;

  /// The subscriber's number with the hyphen before its last four digits.
  String get _hyphenated {
    final split = subscriber.length - 4;
    return '${subscriber.substring(0, split)}-${subscriber.substring(split)}';
  }

  /// The number written in [format].
  String format(PhoneFormat format) => switch (format) {
    PhoneFormat.national => '($areaCode) $_hyphenated',
    PhoneFormat.international => '+$countryCode $areaCode $_hyphenated',
    PhoneFormat.e164 => '+$countryCode$areaCode$subscriber',
    PhoneFormat.digits => '$areaCode$subscriber',
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhoneModel &&
          other.areaCode == areaCode &&
          other.subscriber == subscriber);

  @override
  int get hashCode => Object.hash(areaCode, subscriber);

  @override
  String toString() => 'PhoneModel(${format(PhoneFormat.national)})';
}
